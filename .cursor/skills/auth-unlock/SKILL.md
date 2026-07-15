---
name: auth-unlock
description: 修改主密码设置、解锁页、改主密码流程时使用。
---

# auth-unlock

## 何时用

Setup/Unlock UI、改密对话框、门控逻辑。

## 步骤

1. 读 `@docs/architecture/modules/ui-navigation.md`、`crypto-vault.md`
2. 主密码最短 8 位；确认一致
3. 文案保留「遗忘不可找回」
4. 改密必须 `changeMasterPassword`（全量重加密）
5. 验证：`flutter analyze`

## 关键路径

`lib/features/unlock/`、`lib/features/settings/settings_page.dart`、`lib/app.dart`
