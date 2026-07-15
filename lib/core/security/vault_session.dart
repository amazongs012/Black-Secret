import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/widgets.dart';

/// Holds the in-memory vault key and auto-locks after background timeout.
class VaultSession extends ChangeNotifier with WidgetsBindingObserver {
  VaultSession({this.lockAfter = const Duration(seconds: 60)});

  final Duration lockAfter;

  SecretKey? _vaultKey;
  Uint8List? _vaultKeyBytes;
  DateTime? _pausedAt;
  bool _locked = true;

  bool get isUnlocked => !_locked && _vaultKey != null;
  SecretKey? get vaultKey => _vaultKey;
  Uint8List? get vaultKeyBytes => _vaultKeyBytes;

  void attach() {
    WidgetsBinding.instance.addObserver(this);
  }

  void detach() {
    WidgetsBinding.instance.removeObserver(this);
  }

  void unlock(SecretKey key, Uint8List keyBytes) {
    _vaultKey = key;
    _vaultKeyBytes = Uint8List.fromList(keyBytes);
    _locked = false;
    _pausedAt = null;
    notifyListeners();
  }

  void lock() {
    _vaultKey = null;
    _vaultKeyBytes = null;
    _locked = true;
    _pausedAt = null;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedAt != null &&
          DateTime.now().difference(_pausedAt!) >= lockAfter &&
          isUnlocked) {
        lock();
      }
      _pausedAt = null;
    }
  }
}
