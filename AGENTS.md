# Black Secret — Agent 入口

完全离线的个人密码保险库（Flutter → Android APK）。Agent 默认先读本文件。

## 命令

- 依赖：`flutter pub get`
- 分析：`flutter analyze`
- 测试：`flutter test`
- 运行：`flutter run`
- Release APK：`flutter build apk --release`
- 产物：`build/app/outputs/flutter-apk/app-release.apk`

可选国内镜像：

```powershell
$env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
```

勿编造未存在的 npm / pip / `dev.ps1` 脚本。

## 硬约束

1. **完全离线**：禁止为业务引入网络权限、遥测、云同步。
2. **密钥不落盘明文**：条目经 AES-GCM 后入 Hive；主密码只作 PBKDF2 派生。
3. **业务经仓库**：UI 不直接读写 Hive / 加密细节；走 `VaultRepository`。
4. **改备份/加密格式**：须保持兼容或明确迁移与 version 递增。
5. **未认可方案前不改代码**（规划阶段）。

## 文档地图

| 文档 | 用途 |
|------|------|
| [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) | 对话续接摘要 |
| [DESIGN.md](DESIGN.md) | UI 色板与页面优先级 |
| [docs/architecture/README.md](docs/architecture/README.md) | 架构索引 |
| [docs/common-errors/README.md](docs/common-errors/README.md) | 踩坑库 |
| [cursor-harness-bootstrap-prompt.md](cursor-harness-bootstrap-prompt.md) | Harness 脚手架说明 |
| `.cursor/rules/` | plan / review / 项目规则 |
| `.cursor/skills/` | 场景 Skill |

## 架构速查

- 启动：`lib/main.dart` → Storage / Session / Repository → `MultiProvider`
- 门控：`lib/app.dart` `_RootGate`（Setup → Unlock → Home）
- 加密：`lib/core/crypto/vault_crypto.dart`
- 业务：`lib/data/repositories/vault_repository.dart`
- Android：`com.blacksecret.vault`，`FlutterFragmentActivity`，Manifest 移除 `INTERNET`

## 验证

改动后至少：`flutter analyze` + `flutter test`。动 `android/` 或发布时再 `flutter build apk --release`。
