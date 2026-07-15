# hive-storage

## 职责

应用私有目录下的 Hive boxes。

## 路径

- `lib/data/local/vault_storage.dart`

## 布局

| Box | 内容 |
|-----|------|
| `vault_meta_box` | key=`meta` → JSON（salt/verifier/biometric/iterations）base64 字段 |
| `vault_entries_box` | key=`entryId` → **密文字符串**（base64 AES-GCM 包） |

初始化：`Hive.initFlutter(applicationSupportDirectory)`。

## 注意

Meta 非密文（仅有公开 salt 与 verifier）；机密在条目密文与内存 `vaultKey`。
