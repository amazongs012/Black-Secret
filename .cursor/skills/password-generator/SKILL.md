---
name: password-generator
description: 修改密码生成器字符池、长度或 UI sheet 时使用。
---

# password-generator

## 何时用

改字符集、保证策略、底部面板交互。

## 步骤

1. 读 `@docs/architecture/modules/password-generator.md`
2. 使用 `Random.secure()`
3. 至少一类字符；保证每类至少一个
4. 更新 `test/password_generator_test.dart`
5. 保持从 `EntryEditPage` 回填密码框

## 关键路径

`lib/core/crypto/password_generator.dart`、`lib/features/generator/generator_sheet.dart`
