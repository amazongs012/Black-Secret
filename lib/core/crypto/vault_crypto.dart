import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// 保险库加密原语：PBKDF2 派生、HMAC verifier、AES-GCM 加解密。
///
/// 主密码不落盘，仅与 salt 一起派生 [SecretKey]；条目明文经 AES-GCM 后再写入存储。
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

  /// 生成密码学安全的随机字节。
  static Uint8List randomBytes(int length) {
    final rnd = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => rnd.nextInt(256)),
    );
  }

  /// 用主密码与 salt 派生 AES 密钥（PBKDF2-HMAC-SHA256）。
  static Future<SecretKey> deriveKey(
    String masterPassword,
    List<int> salt,
  ) {
    return _pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(masterPassword)),
      nonce: salt,
    );
  }

  /// 提取 [SecretKey] 的原始字节（用于指纹包装等）。
  static Future<Uint8List> keyBytes(SecretKey key) async {
    final data = await key.extractBytes();
    return Uint8List.fromList(data);
  }

  /// 由密钥生成主密码 verifier（HMAC，不保存主密码本身）。
  static Future<Uint8List> createVerifier(SecretKey key) async {
    final mac = await Hmac.sha256().calculateMac(
      utf8.encode(verifierMessage),
      secretKey: key,
    );
    return Uint8List.fromList(mac.bytes);
  }

  /// 校验主密码是否与已存 salt / verifier 匹配（常量时间比较）。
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

  /// AES-GCM 加密；返回 `nonce || mac || cipherText`。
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

  /// 解密 [encryptBytes] 产出的载荷。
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

  /// UTF-8 明文 → AES-GCM → Base64 字符串（Hive 条目形态）。
  static Future<String> encryptUtf8(String plaintext, SecretKey key) async {
    final bytes = await encryptBytes(utf8.encode(plaintext), key);
    return base64Encode(bytes);
  }

  /// Base64 密文 → 解密为 UTF-8 字符串。
  static Future<String> decryptUtf8(String payloadB64, SecretKey key) async {
    final bytes = await decryptBytes(base64Decode(payloadB64), key);
    return utf8.decode(bytes);
  }
}
