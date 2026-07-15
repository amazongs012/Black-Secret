import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class VaultCrypto {
  static const int saltLength = 16;
  static const int keyLength = 32;
  static const int pbkdf2Iterations = 210000;
  static const String verifierMessage = 'black-secret-vault-v1';

  static final Pbkdf2 _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: pbkdf2Iterations,
    bits: keyLength * 8,
  );

  static final AesGcm _aesGcm = AesGcm.with256bits();

  static Uint8List randomBytes(int length) {
    final rnd = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => rnd.nextInt(256)),
    );
  }

  static Future<SecretKey> deriveKey(
    String masterPassword,
    List<int> salt,
  ) {
    return _pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(masterPassword)),
      nonce: salt,
    );
  }

  static Future<Uint8List> keyBytes(SecretKey key) async {
    final data = await key.extractBytes();
    return Uint8List.fromList(data);
  }

  static Future<Uint8List> createVerifier(SecretKey key) async {
    final mac = await Hmac.sha256().calculateMac(
      utf8.encode(verifierMessage),
      secretKey: key,
    );
    return Uint8List.fromList(mac.bytes);
  }

  static Future<bool> verifyMasterPassword(
    String masterPassword,
    List<int> salt,
    List<int> expectedVerifier,
  ) async {
    final key = await deriveKey(masterPassword, salt);
    final actual = await createVerifier(key);
    if (actual.length != expectedVerifier.length) {
      return false;
    }
    var diff = 0;
    for (var i = 0; i < actual.length; i++) {
      diff |= actual[i] ^ expectedVerifier[i];
    }
    return diff == 0;
  }

  static Future<Uint8List> encryptBytes(
    List<int> plaintext,
    SecretKey key,
  ) async {
    final nonce = randomBytes(12);
    final secretBox = await _aesGcm.encrypt(
      plaintext,
      secretKey: key,
      nonce: nonce,
    );
    // nonce || mac || cipherText
    return Uint8List.fromList([
      ...secretBox.nonce,
      ...secretBox.mac.bytes,
      ...secretBox.cipherText,
    ]);
  }

  static Future<Uint8List> decryptBytes(
    List<int> payload,
    SecretKey key,
  ) async {
    if (payload.length < 12 + 16) {
      throw StateError('Ciphertext too short');
    }
    final nonce = payload.sublist(0, 12);
    final macBytes = payload.sublist(12, 28);
    final cipherText = payload.sublist(28);
    final clear = await _aesGcm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
      secretKey: key,
    );
    return Uint8List.fromList(clear);
  }

  static Future<String> encryptUtf8(String plaintext, SecretKey key) async {
    final bytes = await encryptBytes(utf8.encode(plaintext), key);
    return base64Encode(bytes);
  }

  static Future<String> decryptUtf8(String payloadB64, SecretKey key) async {
    final bytes = await decryptBytes(base64Decode(payloadB64), key);
    return utf8.decode(bytes);
  }
}
