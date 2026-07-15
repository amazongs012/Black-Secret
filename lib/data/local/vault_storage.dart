import 'dart:convert';
import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/vault_meta.dart';

class VaultStorage {
  static const _metaBox = 'vault_meta_box';
  static const _entriesBox = 'vault_entries_box';
  static const _metaKey = 'meta';

  Box<String>? _meta;
  Box<String>? _entries;

  Future<void> init() async {
    final dir = await getApplicationSupportDirectory();
    await Hive.initFlutter(dir.path);
    _meta = await Hive.openBox<String>(_metaBox);
    _entries = await Hive.openBox<String>(_entriesBox);
  }

  bool get isInitialized => _meta != null && _entries != null;

  VaultMeta? readMeta() {
    final raw = _meta!.get(_metaKey);
    if (raw == null) return null;
    return VaultMeta.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> writeMeta(VaultMeta meta) async {
    await _meta!.put(_metaKey, jsonEncode(meta.toJson()));
  }

  Map<String, String> readEncryptedEntries() {
    return Map<String, String>.from(_entries!.toMap());
  }

  Future<void> putEncryptedEntry(String id, String ciphertext) async {
    await _entries!.put(id, ciphertext);
  }

  Future<void> deleteEncryptedEntry(String id) async {
    await _entries!.delete(id);
  }

  Future<void> replaceAllEncryptedEntries(Map<String, String> map) async {
    await _entries!.clear();
    await _entries!.putAll(map);
  }

  Future<void> clearAll() async {
    await _entries!.clear();
    await _meta!.clear();
  }

  Future<File> metaFileProbe() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/vault');
  }
}
