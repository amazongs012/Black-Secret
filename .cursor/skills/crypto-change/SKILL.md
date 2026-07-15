---
name: crypto-change
description: 修改 PBKDF2/AES-GCM/verifier 时使用。涉及 lib/core/crypto/vault_crypto.dart 与密钥兼容。
---

# crypto-change

## 何时用

改迭代次数、算法、nonce/mac 布局、verifier 消息。

## 步骤

1. 读 `@docs/architecture/modules/crypto-vault.md`
2. 评估存量 Hive 条目与 `.bsvault` 是否兼容
3. 不兼容则设计迁移或 bump 备份 `version`
4. 更新 `test/vault_crypto_test.dart`
5. `flutter test` 通过

## 禁止

削弱迭代次数「为了快」；明文记录密钥；跳过测试。

## 关键路径

`lib/core/crypto/vault_crypto.dart`
