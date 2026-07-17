import 'dart:convert';
import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/vault_meta.dart';

/// Hive 本地存储：保险库元数据与条目密文。
///
/// 只存 JSON 序列化的 [VaultMeta] 与 Base64 密文字符串，不含明文密码。
class VaultStorage {
  static const _metaBox = 'vault_meta_box';
  static const _entriesBox = 'vault_entries_box';
  static const _metaKey = 'meta';

  Box<String>? _meta;
  Box<String>? _entries;

  /// 在应用支持目录初始化 Hive 并打开两个 Box。
  Future<void> init() async {
    final dir = await getApplicationSupportDirectory();
    await Hive.initFlutter(dir.path);
    _meta = await Hive.openBox<String>(_metaBox);
    _entries = await Hive.openBox<String>(_entriesBox);
  }

  bool get isInitialized => _meta != null && _entries != null;

  /// 读取保险库元数据；尚未建库时返回 null。
  VaultMeta? readMeta() {
    final raw = _meta!.get(_metaKey);
    if (raw == null) return null;
    return VaultMeta.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// 写入 / 更新元数据。
  Future<void> writeMeta(VaultMeta meta) async {
    await _meta!.put(_metaKey, jsonEncode(meta.toJson()));
  }

  /// 读取全部条目密文（id → ciphertext）。
  Map<String, String> readEncryptedEntries() {
    return Map<String, String>.from(_entries!.toMap());
  }

  /// 写入或覆盖单条密文。
  Future<void> putEncryptedEntry(String id, String ciphertext) async {
    await _entries!.put(id, ciphertext);
  }

  /// 删除单条密文。
  Future<void> deleteEncryptedEntry(String id) async {
    await _entries!.delete(id);
  }

  /// 用给定映射整体替换条目 Box（改密重加密、导入等）。
  Future<void> replaceAllEncryptedEntries(Map<String, String> map) async {
    await _entries!.clear();
    await _entries!.putAll(map);
  }

  /// 清空元数据与全部条目。
  Future<void> clearAll() async {
    await _entries!.clear();
    await _meta!.clear();
  }

  /// 探测应用支持目录下的路径（调试用）。
  Future<File> metaFileProbe() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/vault');
  }
}
