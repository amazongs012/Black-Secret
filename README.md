# Black Secret

完全离线的个人密码保险库。构建为 Android APK，可在具备 **Android 兼容层** 的鸿蒙设备上安装运行。

## 功能

- 主密码创建 / 解锁（PBKDF2 + AES-256-GCM）
- 指纹解锁（系统 Keystore + `local_auth`）
- 账号条目增删改查与搜索
- 密码生成器
- 本地加密备份导入 / 导出（`.bsvault`）
- 无网络权限、无云同步

## 环境要求

- Flutter SDK ≥ 3.3（稳定版）
- JDK 17
- Android SDK（platform 35 + build-tools）

本机若已安装 Flutter，请将其 `bin` 加入 `PATH`。国内网络可设置镜像：

```powershell
$env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
```

## 构建

```powershell
cd "e:\PythonProject\Black Secret"
flutter pub get
flutter test
flutter build apk --release
```

产物路径：

`build/app/outputs/flutter-apk/app-release.apk`

应用 ID：`com.blacksecret.vault`

## 鸿蒙安装

1. 将 `app-release.apk` 拷贝到手机。
2. 在系统设置中允许「安装未知应用」。
3. 点击 APK 安装。

需设备仍提供 Android 应用兼容能力（多数 HarmonyOS 3/4 及过渡机型）。**纯血 HarmonyOS NEXT（无 Android 兼容）无法直接安装本 APK。**

## 安全说明

- 主密码仅用于本地密钥派生，不会出设备、不会上传。
- 忘记主密码后，现有数据无法解密。
- 指纹仅为便捷解锁；首次或更换设备后需用主密码解锁一次以写入包装密钥。
- 备份文件（`.bsvault`）本身已加密，请存放在安全位置，并牢记导出时使用的主密码。
- 复制密码后请尽快粘贴，避免长期留在剪贴板。

## 项目结构

```
lib/
  core/crypto/       # PBKDF2、AES-GCM、备份编解码、密码生成
  core/security/     # 会话锁定、指纹密钥
  data/              # 模型、Hive 存储、仓库
  features/          # 解锁、列表、编辑、生成器、设置、备份
  ui/theme/
android/             # 无 INTERNET 权限；USE_BIOMETRIC
```

## AI 开发

- Agent 入口：[AGENTS.md](AGENTS.md) · 对话上下文：[PROJECT_CONTEXT.md](PROJECT_CONTEXT.md)
- 架构：[docs/architecture/README.md](docs/architecture/README.md) · 踩坑：[docs/common-errors/README.md](docs/common-errors/README.md)
- 设计：[DESIGN.md](DESIGN.md)
- Cursor：`.cursor/rules/`（plan / review）· `.cursor/skills/`
- 工作流：按 plan 规则出方案 → 确认后实现 → review-and-simplify 收尾
- 约束：完全离线；改加密/备份格式须保持兼容或明确迁移
