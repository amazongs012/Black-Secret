# biometric

## 职责

系统生物识别成功后，从 secure storage 取回包装的 `vaultKey`。

## 路径

- `lib/core/security/biometric_key_store.dart`
- 仓库开关：`VaultRepository.setBiometricEnabled` / `unlockWithBiometrics`
- Android：`MainActivity` 必须为 `FlutterFragmentActivity`

## 要点

- Key：`wrapped_vault_key_v1`（base64）
- 开启时需现场通过 `authenticate`
- 关闭或清空保险库时 `clearWrappedKey`
- **不能**用指纹恢复遗忘的主密码

## 正例 / 反例

- 正：主密码解锁成功后再写入包装密钥。
- 反：用 `FlutterActivity` 导致 local_auth 失败。
