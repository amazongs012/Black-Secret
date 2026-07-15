# Black Secret — 对话上下文

> 开新对话时 `@PROJECT_CONTEXT.md` + `@AGENTS.md`。详规见 `docs/architecture/`。

## 产品一句话

完全离线本地密码库：主密码 + 可选指纹 + 密码生成器 + `.bsvault` 备份。包名 `com.blacksecret.vault`。

## 运行环境注意

| 环境 | 本 Flutter APK |
|------|----------------|
| Android / 旧鸿蒙兼容层 | 可直装 |
| 纯血鸿蒙 5/6.x | 系统直装不可；可用**卓易通**侧载 |
| 长期方案 | ArkTS 原生 HAP（尚未实现） |

## 关键路径

```
lib/main.dart
lib/app.dart                          # _RootGate
lib/core/crypto/vault_crypto.dart
lib/core/crypto/backup_codec.dart
lib/core/security/vault_session.dart
lib/core/security/biometric_key_store.dart
lib/data/local/vault_storage.dart
lib/data/repositories/vault_repository.dart
lib/features/{unlock,vault_list,entry_edit,generator,settings,backup}/
lib/ui/theme/app_theme.dart
android/app/src/main/AndroidManifest.xml
android/app/src/main/kotlin/com/blacksecret/vault/MainActivity.kt
```

## 密钥流（摘要）

`主密码` → PBKDF2(salt) → `vaultKey` → AES-GCM(条目 JSON) → Hive。  
`verifier` = HMAC(`vaultKey`)，用于校验主密码。指纹只包装 `vaultKey`，不能找回主密码。

## 里程碑

- [x] Flutter 离线 MVP（解锁 / CRUD / 生成器 / 指纹 / 备份）
- [x] Release APK 可构建
- [x] Cursor Harness 文档与 Skills
- [ ] （可选）鸿蒙原生 HAP

## Agent 指令短链

- 命令与约束 → `@AGENTS.md`
- 改 UI → `@DESIGN.md`
- 改加密/备份 → `@docs/architecture/modules/`
- 踩坑 → `@docs/common-errors/`
