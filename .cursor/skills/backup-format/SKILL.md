---
name: backup-format
description: 修改 .bsvault 编解码或导入导出行为时使用。
---

# backup-format

## 何时用

改 magic、version、内层 JSON、导入合并策略。

## 步骤

1. 读 `@docs/architecture/modules/backup-bsvault.md`
2. 破坏性变更递增 `BackupCodec.version`
3. 导出前校验主密码；导入覆盖需二次确认
4. 更新 `test/vault_crypto_test.dart` 中 backup 用例
5. `flutter test`

## 关键路径

`lib/core/crypto/backup_codec.dart`、`lib/features/settings/settings_page.dart`
