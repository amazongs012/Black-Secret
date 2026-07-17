import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../core/crypto/backup_codec.dart';
import '../../core/crypto/vault_crypto.dart';
import '../../core/security/biometric_key_store.dart';
import '../../core/security/vault_session.dart';
import '../local/vault_storage.dart';
import '../models/credential_entry.dart';
import '../models/vault_meta.dart';

/// 保险库业务唯一入口：建库、解锁、条目 CRUD、改密、备份与清空。
///
/// UI 应只依赖本类，勿直接读写 Hive 或调用加密细节。
/// 会话锁定时会清空内存中的条目明文。
class VaultRepository extends ChangeNotifier {
  VaultRepository({
    required VaultStorage storage,
    required VaultSession session,
    required BiometricKeyStore biometricKeyStore,
  })  : _storage = storage,
        _session = session,
        _biometric = biometricKeyStore {
    _session.addListener(_onSessionChanged);
  }

  final VaultStorage _storage;
  final VaultSession _session;
  final BiometricKeyStore _biometric;
  final _uuid = const Uuid();

  final List<CredentialEntry> _entries = [];
  VaultMeta? _meta;
  String? _lastError;

  void _onSessionChanged() {
    if (!_session.isUnlocked && _entries.isNotEmpty) {
      _entries.clear();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    super.dispose();
  }

  /// 按更新时间倒序的只读条目列表。
  List<CredentialEntry> get entries {
    final sorted = List<CredentialEntry>.from(_entries)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(sorted);
  }
  VaultMeta? get meta => _meta;
  bool get hasVault => _meta != null;
  bool get isUnlocked => _session.isUnlocked;
  bool get biometricEnabled => _meta?.biometricEnabled ?? false;
  String? get lastError => _lastError;

  /// 从存储加载元数据（不解密条目）。
  Future<void> load() async {
    _meta = _storage.readMeta();
    notifyListeners();
  }

  /// 首次创建保险库：派生密钥、写入 meta，并解锁会话。
  Future<bool> setupMasterPassword(String password) async {
    try {
      final salt = VaultCrypto.randomBytes(VaultCrypto.saltLength);
      final key = await VaultCrypto.deriveKey(password, salt);
      final keyBytes = await VaultCrypto.keyBytes(key);
      final verifier = await VaultCrypto.createVerifier(key);
      _meta = VaultMeta(salt: salt, verifier: verifier);
      await _storage.writeMeta(_meta!);
      await _storage.replaceAllEncryptedEntries({});
      _entries.clear();
      _session.unlock(key, keyBytes);
      _lastError = null;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// 用主密码校验 verifier 并解锁，随后解密全部条目。
  Future<bool> unlockWithMasterPassword(String password) async {
    final meta = _meta;
    if (meta == null) {
      _lastError = '尚未创建保险库';
      notifyListeners();
      return false;
    }
    final ok = await VaultCrypto.verifyMasterPassword(
      password,
      meta.salt,
      meta.verifier,
    );
    if (!ok) {
      _lastError = '主密码不正确';
      notifyListeners();
      return false;
    }
    final key = await VaultCrypto.deriveKey(password, meta.salt);
    final keyBytes = await VaultCrypto.keyBytes(key);
    _session.unlock(key, keyBytes);
    await _loadEntries();
    if (meta.biometricEnabled) {
      await _biometric.saveWrappedKey(keyBytes);
    }
    _lastError = null;
    notifyListeners();
    return true;
  }

  /// 生物识别通过后，从 Secure Storage 取包装密钥解锁。
  Future<bool> unlockWithBiometrics() async {
    final meta = _meta;
    if (meta == null || !meta.biometricEnabled) {
      _lastError = '未启用指纹解锁';
      notifyListeners();
      return false;
    }
    final can = await _biometric.canCheckBiometrics();
    if (!can) {
      _lastError = '设备不支持生物识别';
      notifyListeners();
      return false;
    }
    final authed = await _biometric.authenticate();
    if (!authed) {
      _lastError = '生物识别失败';
      notifyListeners();
      return false;
    }
    final bytes = await _biometric.readWrappedKey();
    if (bytes == null) {
      _lastError = '未找到指纹密钥，请使用主密码解锁一次';
      notifyListeners();
      return false;
    }
    final key = SecretKey(bytes);
    _session.unlock(key, bytes);
    await _loadEntries();
    _lastError = null;
    notifyListeners();
    return true;
  }

  /// 开关指纹解锁；开启时需已解锁并写入包装密钥。
  Future<bool> setBiometricEnabled(bool enabled) async {
    final meta = _meta;
    final keyBytes = _session.vaultKeyBytes;
    if (meta == null || keyBytes == null || !_session.isUnlocked) {
      _lastError = '请先解锁保险库';
      notifyListeners();
      return false;
    }
    if (enabled) {
      final can = await _biometric.canCheckBiometrics();
      if (!can) {
        _lastError = '设备不支持生物识别';
        notifyListeners();
        return false;
      }
      final ok = await _biometric.authenticate(reason: '确认开启指纹解锁');
      if (!ok) {
        _lastError = '生物识别未通过';
        notifyListeners();
        return false;
      }
      await _biometric.saveWrappedKey(keyBytes);
    } else {
      await _biometric.clearWrappedKey();
    }
    _meta = meta.copyWith(biometricEnabled: enabled);
    await _storage.writeMeta(_meta!);
    _lastError = null;
    notifyListeners();
    return true;
  }

  /// 修改主密码：用新密钥重加密全部条目并更新 salt / verifier。
  Future<bool> changeMasterPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final meta = _meta;
    if (meta == null) return false;
    final ok = await VaultCrypto.verifyMasterPassword(
      currentPassword,
      meta.salt,
      meta.verifier,
    );
    if (!ok) {
      _lastError = '当前主密码不正确';
      notifyListeners();
      return false;
    }
    if (!_session.isUnlocked) {
      await unlockWithMasterPassword(currentPassword);
    }
    final newSalt = VaultCrypto.randomBytes(VaultCrypto.saltLength);
    final newKey = await VaultCrypto.deriveKey(newPassword, newSalt);
    final newKeyBytes = await VaultCrypto.keyBytes(newKey);
    final verifier = await VaultCrypto.createVerifier(newKey);

    final reencrypted = <String, String>{};
    for (final entry in _entries) {
      reencrypted[entry.id] =
          await VaultCrypto.encryptUtf8(jsonEncode(entry.toJson()), newKey);
    }
    await _storage.replaceAllEncryptedEntries(reencrypted);
    _meta = VaultMeta(
      salt: newSalt,
      verifier: verifier,
      biometricEnabled: meta.biometricEnabled,
    );
    await _storage.writeMeta(_meta!);
    _session.unlock(newKey, newKeyBytes);
    if (_meta!.biometricEnabled) {
      await _biometric.saveWrappedKey(newKeyBytes);
    }
    _lastError = null;
    notifyListeners();
    return true;
  }

  Future<void> _loadEntries() async {
    final key = _session.vaultKey;
    if (key == null) return;
    final raw = _storage.readEncryptedEntries();
    _entries.clear();
    for (final item in raw.entries) {
      try {
        final json = await VaultCrypto.decryptUtf8(item.value, key);
        _entries.add(
          CredentialEntry.fromJson(jsonDecode(json) as Map<String, dynamic>),
        );
      } catch (_) {
        // Skip corrupt rows rather than crashing the vault.
      }
    }
  }

  /// 加密并持久化条目（新建或更新），刷新 [updatedAt]。
  Future<CredentialEntry> saveEntry(CredentialEntry entry) async {
    final key = _session.vaultKey;
    if (key == null) {
      throw StateError('Vault locked');
    }
    final updated = entry.copyWith(updatedAt: DateTime.now());
    final cipher =
        await VaultCrypto.encryptUtf8(jsonEncode(updated.toJson()), key);
    await _storage.putEncryptedEntry(updated.id, cipher);
    final index = _entries.indexWhere((e) => e.id == updated.id);
    if (index >= 0) {
      _entries[index] = updated;
    } else {
      _entries.add(updated);
    }
    notifyListeners();
    return updated;
  }

  /// 创建空白新条目（尚未落盘）。
  CredentialEntry createBlank() {
    return CredentialEntry(
      id: _uuid.v4(),
      title: '',
      username: '',
      password: '',
    );
  }

  /// 删除指定条目的密文与内存副本。
  Future<void> deleteEntry(String id) async {
    await _storage.deleteEncryptedEntry(id);
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  /// 清空内存条目并锁定会话。
  void lock() {
    _entries.clear();
    _session.lock();
    notifyListeners();
  }

  /// 校验主密码后导出 `.bsvault` 加密备份字节。
  Future<Uint8List> exportBackup(String masterPassword) async {
    final meta = _meta;
    if (meta == null || !_session.isUnlocked) {
      throw StateError('Vault locked');
    }
    final ok = await VaultCrypto.verifyMasterPassword(
      masterPassword,
      meta.salt,
      meta.verifier,
    );
    if (!ok) {
      throw StateError('主密码不正确');
    }
    final payload = jsonEncode({
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'entries': _entries.map((e) => e.toJson()).toList(),
    });
    return BackupCodec.encode(
      jsonPayload: payload,
      masterPassword: masterPassword,
    );
  }

  /// 导入备份；[replace] 为 true 时覆盖当前全部条目。
  Future<void> importBackup({
    required Uint8List bytes,
    required String masterPassword,
    bool replace = true,
  }) async {
    final jsonStr = await BackupCodec.decode(
      fileBytes: bytes,
      masterPassword: masterPassword,
    );
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;
    final list = (data['entries'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>()
        .map(CredentialEntry.fromJson)
        .toList();

    if (!_session.isUnlocked) {
      // Import into a locked vault only allowed when vault exists and password matches.
      final unlocked = await unlockWithMasterPassword(masterPassword);
      if (!unlocked) {
        throw StateError(_lastError ?? '无法解锁');
      }
    }

    final key = _session.vaultKey!;
    if (replace) {
      _entries
        ..clear()
        ..addAll(list);
    } else {
      final byId = {for (final e in _entries) e.id: e};
      for (final e in list) {
        byId[e.id] = e;
      }
      _entries
        ..clear()
        ..addAll(byId.values);
    }

    final map = <String, String>{};
    for (final entry in _entries) {
      map[entry.id] =
          await VaultCrypto.encryptUtf8(jsonEncode(entry.toJson()), key);
    }
    await _storage.replaceAllEncryptedEntries(map);
    notifyListeners();
  }

  /// 清空本地保险库与指纹包装密钥，回到未建库状态。
  Future<void> wipeVault() async {
    await _storage.clearAll();
    await _biometric.clearWrappedKey();
    _entries.clear();
    _meta = null;
    _session.lock();
    notifyListeners();
  }
}
