import 'dart:convert';
import 'dart:typed_data';

/// 保险库元数据：salt、verifier、指纹开关与 PBKDF2 迭代次数。
///
/// 不含主密码明文；verifier 用于校验输入是否正确。
class VaultMeta {
  VaultMeta({
    required this.salt,
    required this.verifier,
    this.biometricEnabled = false,
    this.iterations = 210000,
  });

  final Uint8List salt;
  final Uint8List verifier;
  final bool biometricEnabled;
  final int iterations;

  VaultMeta copyWith({
    Uint8List? salt,
    Uint8List? verifier,
    bool? biometricEnabled,
    int? iterations,
  }) {
    return VaultMeta(
      salt: salt ?? this.salt,
      verifier: verifier ?? this.verifier,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      iterations: iterations ?? this.iterations,
    );
  }

  Map<String, dynamic> toJson() => {
        'salt': base64Encode(salt),
        'verifier': base64Encode(verifier),
        'biometricEnabled': biometricEnabled,
        'iterations': iterations,
      };

  factory VaultMeta.fromJson(Map<String, dynamic> json) {
    return VaultMeta(
      salt: Uint8List.fromList(base64Decode(json['salt'] as String)),
      verifier: Uint8List.fromList(base64Decode(json['verifier'] as String)),
      biometricEnabled: json['biometricEnabled'] as bool? ?? false,
      iterations: json['iterations'] as int? ?? 210000,
    );
  }
}
