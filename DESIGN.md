# DESIGN.md — Black Secret

来源：`lib/ui/theme/app_theme.dart`。改 UI 前先读本文件。

## 色板

| Token | Hex | 用途 |
|-------|-----|------|
| `ink` | `#1A1C1E` | 主文字 |
| `paper` | `#F2EFE8` | 页面背景 |
| `accent` | `#0F6B5C` | 主按钮 / 强调 |
| `accentMuted` | `#2A9D8F` | secondary |
| `danger` | `#9B2C2C` | 删除 / 错误 |
| `line` | `#D8D2C4` | 边框 |

主题：Material 3 light；`fontFamily: Segoe UI`。

## 页面优先级

1. Setup / Unlock（品牌名「Black Secret」为标题级，说明短句）
2. Home 列表 + 搜索
3. EntryEdit
4. Generator bottom sheet
5. Settings

## 组件约定

- 优先：Material `TextField` / `ElevatedButton` / `ListTile` / `SwitchListTile`
- 列表项：浅白半透明圆角行，非卡片堆砌
- 勿引入未声明的第三方 UI kit
- 避免默认「紫色渐变 AI 风」、过度 glow、圆角胶囊堆叠

## 文案

- 主密码不可找回须明确告知（Setup）
- 复制密码后提示尽快粘贴
