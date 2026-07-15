import 'dart:typed_data';

import '../../data/repositories/vault_repository.dart';

/// Thin facade for offline backup export/import used by settings UI.
class BackupService {
  BackupService(this._repo);

  final VaultRepository _repo;

  Future<Uint8List> export(String masterPassword) =>
      _repo.exportBackup(masterPassword);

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
