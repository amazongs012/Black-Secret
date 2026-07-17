import 'dart:typed_data';

import '../../data/repositories/vault_repository.dart';

/// 离线备份导出/导入的薄封装，供设置等 UI 调用。
///
/// 实际编解码与校验逻辑在 [VaultRepository] 与 `BackupCodec`。
class BackupService {
  BackupService(this._repo);

  final VaultRepository _repo;

  /// 导出加密备份字节。
  Future<Uint8List> export(String masterPassword) =>
      _repo.exportBackup(masterPassword);

  /// 导入并覆盖当前保险库条目。
  Future<void> importReplace({
    required Uint8List bytes,
    required String masterPassword,
  }) {
    return _repo.importBackup(
      bytes: bytes,
      masterPassword: masterPassword,
      replace: true,
    );
  }
}
