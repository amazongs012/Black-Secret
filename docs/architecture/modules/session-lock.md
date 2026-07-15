# session-lock

## 职责

内存中持有 `vaultKey`；后台超时或手动锁定后清密钥。

## 路径

- `lib/core/security/vault_session.dart`
- 联动：`lib/data/repositories/vault_repository.dart`（`_onSessionChanged`）

## 要点

- 默认 `lockAfter = 60s`（paused/inactive 起算，resumed 时判断）
- `lock()` 置空 `SecretKey` 与 bytes
- Repository 监听 Session：未解锁时清空 `_entries`，避免 UI 仍持明文列表

## 正例 / 反例

- 正：锁定后 `_RootGate` 回到 `UnlockPage`，列表内存已空。
- 反：只清 Session 密钥、不清算条目 → 短暂仍可读取密码字段。
