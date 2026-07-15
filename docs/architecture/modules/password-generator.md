# password-generator

## 职责

本地安全随机生成密码。

## 路径

- 逻辑：`lib/core/crypto/password_generator.dart`
- UI：`lib/features/generator/generator_sheet.dart`
- 接入：`EntryEditPage` → `showPasswordGenerator`

## 选项

长度 8–64（默认 16）；大写/小写/数字/符号开关；每个选中字符集至少取 1 个再填充并 shuffle。

排除易混字符（如 `0OIl1` 在池中已裁剪）。至少启用一个字符集，否则抛 `ArgumentError`。
