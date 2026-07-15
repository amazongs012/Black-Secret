# ui-navigation

## 职责

按保险库状态切换页面。

## 路径

- `lib/app.dart` → `_RootGate`
- `lib/features/unlock/setup_page.dart`
- `lib/features/unlock/unlock_page.dart`
- `lib/features/vault_list/home_page.dart`
- `lib/features/entry_edit/entry_edit_page.dart`
- `lib/features/settings/settings_page.dart`

## 门控

| 条件 | 页面 |
|------|------|
| `!hasVault` | SetupPage |
| `hasVault && !isUnlocked` | UnlockPage（可自动尝试指纹） |
| `isUnlocked` | HomePage |

Home → Settings / EntryEdit（`Navigator.push`）；无命名路由表。
