# vault-repository

## 职责

保险库唯一业务入口：建库、解锁、CRUD、改密、备份、指纹、清空。

## 路径

- `lib/data/repositories/vault_repository.dart`
- 模型：`lib/data/models/credential_entry.dart`、`vault_meta.dart`

## 主要 API

| 方法 | 作用 |
|------|------|
| `setupMasterPassword` | 首次建库 |
| `unlockWithMasterPassword` / `unlockWithBiometrics` | 解锁并加载条目 |
| `saveEntry` / `deleteEntry` | 增删改 |
| `changeMasterPassword` | 新 salt + 全量重加密 |
| `exportBackup` / `importBackup` | `.bsvault` |
| `wipeVault` | 清空元数据与条目 |
| `lock` | 清内存并锁 Session |

## 约定

UI（`lib/features/**`）只依赖 Repository / Session，不直接碰 Hive 或 `VaultCrypto`。
