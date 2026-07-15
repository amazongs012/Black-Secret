---
name: vault-feature
description: 修改保险库 CRUD、搜索、清空等业务时使用。入口为 VaultRepository。
---

# vault-feature

## 何时用

增改条目字段、列表搜索、wipe、改密联动。

## 步骤

1. 读 `@docs/architecture/modules/vault-repository.md`
2. 改模型 `CredentialEntry` 时同步 `toJson`/`fromJson` 与备份 payload
3. 写入必须走 `encryptUtf8`；读取走 `decryptUtf8`
4. UI 只调 Repository
5. `flutter analyze` + 相关测试

## 关键路径

`lib/data/repositories/vault_repository.dart`、`lib/data/models/credential_entry.dart`、`lib/features/vault_list/`、`lib/features/entry_edit/`
