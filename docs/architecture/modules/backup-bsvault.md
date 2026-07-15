# backup-bsvault

## 职责

离线加密备份导入导出。

## 路径

- 编解码：`lib/core/crypto/backup_codec.dart`
- 业务：`VaultRepository.exportBackup` / `importBackup`
- UI：`lib/features/settings/settings_page.dart`
- 门面：`lib/features/backup/backup_service.dart`

## 文件格式

```text
magic(8) = BSVAULT\x01
version(1) = 1
salt(16)
encrypted = nonce||mac||cipher  (内含 JSON：entries[])
```

导出前再次校验主密码。导入默认 **覆盖** 当前库并二次确认。

## 变更注意

改 magic/version/内层 JSON schema 须递增 `version` 并处理旧文件。
