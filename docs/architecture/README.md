# 架构文档索引

Black Secret：Flutter 离线密码保险库。

## 密钥与数据流

```text
Setup/Unlock(主密码)
    → PBKDF2(salt) → vaultKey
    → verifier 校验（HMAC）
    → AES-GCM(条目 JSON) ↔ Hive(密文)
可选指纹：secure_storage 包装 vaultKey
备份：独立 salt + AES-GCM → .bsvault
```

## Modules

| 文档 | 说明 |
|------|------|
| [modules/crypto-vault.md](modules/crypto-vault.md) | PBKDF2 / AES-GCM / verifier |
| [modules/session-lock.md](modules/session-lock.md) | 内存密钥与后台锁定 |
| [modules/biometric.md](modules/biometric.md) | 指纹与 Keystore |
| [modules/vault-repository.md](modules/vault-repository.md) | 保险库业务入口 |
| [modules/hive-storage.md](modules/hive-storage.md) | Hive 布局 |
| [modules/backup-bsvault.md](modules/backup-bsvault.md) | 备份格式 |
| [modules/password-generator.md](modules/password-generator.md) | 密码生成 |
| [modules/ui-navigation.md](modules/ui-navigation.md) | 门控与页面 |

## Infrastructure

| 文档 | 说明 |
|------|------|
| [infrastructure/flutter-android.md](infrastructure/flutter-android.md) | Android 宿主 |
| [infrastructure/offline-policy.md](infrastructure/offline-policy.md) | 离线策略 |
| [infrastructure/provider-wiring.md](infrastructure/provider-wiring.md) | Provider 装配 |
| [infrastructure/build-release.md](infrastructure/build-release.md) | Release 构建 |
| [infrastructure/harmony-install.md](infrastructure/harmony-install.md) | 鸿蒙安装 |

## Agent 入口

根目录 [AGENTS.md](../../AGENTS.md) · [PROJECT_CONTEXT.md](../../PROJECT_CONTEXT.md)
