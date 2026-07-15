---
name: flutter-test
description: 编写或修改 Flutter 单元/组件测试时使用。
---

# flutter-test

## 何时用

新增加密、生成器、备份回归测试。

## 步骤

1. 放在 `test/`，命名 `*_test.dart`
2. 加密/备份用 async 测试；不依赖真机指纹
3. 跑 `flutter test`
4. 勿在测试中硬编码用户真实密码库

## 现有

- `test/password_generator_test.dart`
- `test/vault_crypto_test.dart`
- `test/widget_test.dart`（生成器 smoke）
