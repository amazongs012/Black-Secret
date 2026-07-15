---
name: biometric
description: 修改指纹解锁、Keystore 包装密钥时使用。要求 FlutterFragmentActivity。
---

# biometric

## 何时用

开闭指纹、解锁路径、secure storage key 变更。

## 步骤

1. 读 `@docs/architecture/modules/biometric.md`
2. 保持 `MainActivity` 为 `FlutterFragmentActivity`
3. 仅在主密码解锁成功后（或显式确认后）写入包装密钥
4. 关闭/wipe 时删除包装密钥
5. 真机验证；模拟器可能无生物硬件

## 关键路径

`lib/core/security/biometric_key_store.dart`、`VaultRepository.setBiometricEnabled`、`android/.../MainActivity.kt`
