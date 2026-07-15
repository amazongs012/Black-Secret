# crypto-vault

## 职责

主密码派生、校验、条目级 AES-GCM 加解密。

## 路径

- `lib/core/crypto/vault_crypto.dart`

## 要点

| 项 | 值 |
|----|-----|
| KDF | PBKDF2-HMAC-SHA256，`iterations = 210000` |
| salt | 16 字节随机 |
| 密钥长度 | 32 字节（AES-256） |
| AEAD | AES-GCM；payload = `nonce(12) \|\| mac(16) \|\| cipherText` |
| verifier | HMAC-SHA256(`vaultKey`, `"black-secret-vault-v1"`) |

## 正例 / 反例

- 正：用 `verifyMasterPassword` 比较 verifier，常数时间异或累加。
- 反：把主密码或 `vaultKey` 明文写入 Hive / SharedPreferences。

## 变更注意

改 iterations 或 payload 布局属于破坏性变更；须迁移存量库或 bump 备份格式 version。
