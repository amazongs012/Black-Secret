import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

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

  Future<bool> canCheckBiometrics() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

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

  Future<void> saveWrappedKey(Uint8List vaultKey) async {
    await _storage.write(key: _keyName, value: base64Encode(vaultKey));
  }

  Future<Uint8List?> readWrappedKey() async {
    final raw = await _storage.read(key: _keyName);
    if (raw == null) return null;
    return Uint8List.fromList(base64Decode(raw));
  }

  Future<void> clearWrappedKey() async {
    await _storage.delete(key: _keyName);
  }
}
