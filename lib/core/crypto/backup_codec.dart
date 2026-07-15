import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'vault_crypto.dart';

/// Offline backup format:
/// magic(8) | version(1) | salt(16) | enc(nonce|mac|cipher)
class BackupCodec {
  static const List<int> magic = [0x42, 0x53, 0x56, 0x41, 0x55, 0x4C, 0x54, 0x01]; // BSV AULT + marker
  static const int version = 1;

  static Future<Uint8List> encode({
    required String jsonPayload,
    required String masterPassword,
  }) async {
    final salt = VaultCrypto.randomBytes(VaultCrypto.saltLength);
    final key = await VaultCrypto.deriveKey(masterPassword, salt);
    final encrypted = await VaultCrypto.encryptBytes(
      utf8.encode(jsonPayload),
      key,
    );
    return Uint8List.fromList([
      ...magic,
      version,
      ...salt,
      ...encrypted,
    ]);
  }

  static Future<String> decode({
    required Uint8List fileBytes,
    required String masterPassword,
  }) async {
    if (fileBytes.length < 8 + 1 + VaultCrypto.saltLength + 28) {
      throw const FormatException('Backup file too short');
    }
    for (var i = 0; i < magic.length; i++) {
      if (fileBytes[i] != magic[i]) {
        throw const FormatException('Not a Black Secret backup');
      }
    }
    final fileVersion = fileBytes[8];
    if (fileVersion != version) {
      throw FormatException('Unsupported backup version: $fileVersion');
    }
    final saltStart = 9;
    final saltEnd = saltStart + VaultCrypto.saltLength;
    final salt = fileBytes.sublist(saltStart, saltEnd);
    final encrypted = fileBytes.sublist(saltEnd);
    final key = await VaultCrypto.deriveKey(masterPassword, salt);
    final clear = await VaultCrypto.decryptBytes(encrypted, key);
    return utf8.decode(clear);
  }

  static SecretKey secretKeyFromBytes(List<int> bytes) => SecretKey(bytes);
}
