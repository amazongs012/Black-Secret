import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// 指纹解锁辅助：生物识别鉴权 + Secure Storage 中的包装 vaultKey。
///
/// 不存储主密码；仅在用户启用指纹后保存密钥字节。
class BiometricKeyStore {
  BiometricKeyStore({
    FlutterSecureStorage? storage,
    LocalAuthentication? localAuth,
  })  : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            ),
        _localAuth = localAuth ?? LocalAuthentication();

  static const _keyName = 'wrapped_vault_key_v1';

  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuth;

  /// 设备是否支持且可进行生物识别检测。
  Future<bool> canCheckBiometrics() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

  /// 弹出系统生物识别提示。
  Future<bool> authenticate({String reason = '解锁 Black Secret'}) {
    return _localAuth.authenticate(
      localizedReason: reason,
      options: const AuthenticationOptions(
        biometricOnly: true,
        stickyAuth: true,
        useErrorDialogs: true,
      ),
    );
  }

  /// 将 vaultKey 字节写入 Secure Storage（Base64）。
  Future<void> saveWrappedKey(Uint8List vaultKey) async {
    await _storage.write(key: _keyName, value: base64Encode(vaultKey));
  }

  /// 读取已保存的包装密钥；不存在则返回 null。
  Future<Uint8List?> readWrappedKey() async {
    final raw = await _storage.read(key: _keyName);
    if (raw == null) return null;
    return Uint8List.fromList(base64Decode(raw));
  }

  /// 删除 Secure Storage 中的包装密钥。
  Future<void> clearWrappedKey() async {
    await _storage.delete(key: _keyName);
  }
}
