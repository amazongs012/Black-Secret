# provider-wiring

## 路径

`lib/main.dart`

## 装配顺序

1. `VaultStorage.init()`
2. `VaultSession.attach()`（生命周期观察）
3. `BiometricKeyStore` + `VaultRepository` + `repo.load()`
4. `MultiProvider`：`session`、`repo`
5. `BlackSecretApp`

两者均为 `ChangeNotifier`；UI 用 `context.watch` / `read`。
