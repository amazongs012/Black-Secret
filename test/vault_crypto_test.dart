import 'package:black_secret/core/crypto/backup_codec.dart';
import 'package:black_secret/core/crypto/vault_crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// 加密原语与备份编解码单元测试。
void main() {
  test('derive, verify and round-trip encrypt', () async {
    final salt = VaultCrypto.randomBytes(16);
    final key = await VaultCrypto.deriveKey('correct horse battery', salt);
    final verifier = await VaultCrypto.createVerifier(key);

    expect(
      await VaultCrypto.verifyMasterPassword(
        'correct horse battery',
        salt,
        verifier,
      ),
      isTrue,
    );
    expect(
      await VaultCrypto.verifyMasterPassword('wrong', salt, verifier),
      isFalse,
    );

    final cipher = await VaultCrypto.encryptUtf8('secret-note', key);
    final plain = await VaultCrypto.decryptUtf8(cipher, key);
    expect(plain, 'secret-note');
  });

  test('backup encode/decode', () async {
    const password = 'backup-pass-123';
    const payload = '{"entries":[]}';
    final bytes = await BackupCodec.encode(
      jsonPayload: payload,
      masterPassword: password,
    );
    final decoded = await BackupCodec.decode(
      fileBytes: bytes,
      masterPassword: password,
    );
    expect(decoded, payload);
  });
}
