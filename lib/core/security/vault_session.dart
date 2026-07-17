import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/widgets.dart';

/// 会话态：内存持有 vaultKey，后台超时后自动锁定并清空密钥。
class VaultSession extends ChangeNotifier with WidgetsBindingObserver {
  VaultSession({this.lockAfter = const Duration(seconds: 60)});

  /// 进入后台后超过此时长再回前台则锁定。
  final Duration lockAfter;

  SecretKey? _vaultKey;
  Uint8List? _vaultKeyBytes;
  DateTime? _pausedAt;
  bool _locked = true;

  bool get isUnlocked => !_locked && _vaultKey != null;
  SecretKey? get vaultKey => _vaultKey;
  Uint8List? get vaultKeyBytes => _vaultKeyBytes;

  /// 注册应用生命周期观察者（应在 [main] 中调用一次）。
  void attach() {
    WidgetsBinding.instance.addObserver(this);
  }

  /// 取消生命周期观察。
  void detach() {
    WidgetsBinding.instance.removeObserver(this);
  }

  /// 解锁并缓存密钥（仅内存）。
  void unlock(SecretKey key, Uint8List keyBytes) {
    _vaultKey = key;
    _vaultKeyBytes = Uint8List.fromList(keyBytes);
    _locked = false;
    _pausedAt = null;
    notifyListeners();
  }

  /// 锁定并清空内存中的密钥字节。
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
