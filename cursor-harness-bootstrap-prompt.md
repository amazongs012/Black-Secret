# Cursor AI Coding Harness 脚手架提示词（Black Secret 适配版）

> 基于通用 AI Coding Harness 脚手架改写，面向 **Cursor Agent**，并预填 **Black Secret** 仓库事实。
>
> **用法**：在 Cursor 中打开本仓库，新建 Agent 对话，复制下方「提示词正文」执行。若需分阶段落地，按 Phase 0→4 逐步确认；若声明「连续执行」，则 Phase 0 后自动推进。

---

## OpenCode → Cursor 映射

| OpenCode 概念 | Cursor 等价落点 | 说明 |
|---------------|-----------------|------|
| `opencode.json` | `.cursor/rules/` + 根目录 `AGENTS.md` | 项目级 Agent 规则；Cursor 无 `opencode.json` |
| `.opencode/commands/` | `.cursor/rules/*.mdc` 或 `.cursor/commands/` | 工作流提示词；可用 Rule 的 `alwaysApply: false` + 描述触发 |
| `.agents/skills/` | `.cursor/skills/<skill-id>/SKILL.md` | 项目级 Skill |
| `CLAUDE.md` | 软链/引用 `AGENTS.md` | 避免双份正文 |
| MCP 配置 | Cursor Settings → MCP | **不进仓库**；本仓离线，无远端 MCP 依赖 |
| `PROJECT_CONTEXT.md` | 过渡用对话上下文 | 落地 harness 后并入 `docs/architecture/`，保留短链 |

**Cursor 特有能力（写入 harness 时利用）**：

- `@AGENTS.md` / `@docs/...` / `@SKILL.md` 引用
- Plan / Agent / Ask 模式切换
- Background Terminal、真机 / 模拟器验证
- 用户 Rules（全局）+ Project Rules（`.cursor/rules/`）

---

## 本仓 Phase 0 侦察报告（已填，可直接采用）

### 1. 仓库类型

| 项 | 结论 | 证据 |
|----|------|------|
| 类型 | 单体 Flutter 移动应用（Android APK） | `pubspec.yaml`、`lib/`、`android/` |
| 主语言 | Dart（SDK ≥3.3） | `pubspec.yaml` `environment.sdk` |
| 业务 | 完全离线个人密码保险库 | `README.md`、`lib/data/repositories/vault_repository.dart` |
| 目标运行环境 | Android / 鸿蒙兼容层（或卓易通容器）；**非**纯血鸿蒙 HAP | `README.md`、包名 `com.blacksecret.vault` |
| 网络 | 无；Manifest 移除 `INTERNET` | `android/app/src/main/AndroidManifest.xml` |

### 2. 包管理器与脚本

| 维度 | 命令 | 证据 |
|------|------|------|
| 包管理 | `flutter pub get` | `pubspec.yaml` |
| 分析 | `flutter analyze` | `analysis_options.yaml`（flutter_lints） |
| 测试 | `flutter test` | `test/password_generator_test.dart`、`test/vault_crypto_test.dart`、`test/widget_test.dart` |
| Debug 运行 | `flutter run` | Flutter CLI |
| Release APK | `flutter build apk --release` | `README.md`；产物 `build/app/outputs/flutter-apk/app-release.apk` |
| lint | `flutter analyze`（等价） | `analysis_options.yaml` |
| typecheck | 含于 `flutter analyze` | Dart analyzer |
| deploy | 手工拷贝 APK / 卓易通安装 | `README.md` |
| 国内镜像（可选） | `PUB_HOSTED_URL` / `FLUTTER_STORAGE_BASE_URL` | `README.md` |

### 3. 入口与模块边界

| 层 | 入口 | 模块发现机制 |
|----|------|--------------|
| App 启动 | `lib/main.dart` | 初始化 `VaultStorage` → `VaultSession` → `VaultRepository` → `MultiProvider` |
| UI 根 | `lib/app.dart` | `_RootGate`：无库→Setup；未解锁→Unlock；已解锁→Home |
| 加密核心 | `lib/core/crypto/` | `VaultCrypto`、`BackupCodec`、`PasswordGenerator` |
| 会话 / 指纹 | `lib/core/security/` | `VaultSession`（后台 60s 锁）、`BiometricKeyStore` |
| 持久化 | `lib/data/local/vault_storage.dart` | Hive boxes：`vault_meta_box`、`vault_entries_box` |
| 领域仓库 | `lib/data/repositories/vault_repository.dart` | 主密码 / CRUD / 生物识别 / 备份 / 清空 |
| 功能 UI | `lib/features/` | unlock、vault_list、entry_edit、generator、settings、backup |
| 主题 | `lib/ui/theme/app_theme.dart` | `AppTheme.light` |
| Android 宿主 | `android/app/src/main/kotlin/com/blacksecret/vault/MainActivity.kt` | `FlutterFragmentActivity`（local_auth 需要） |

### 4. 数据获取与状态

| 场景 | 方案 | 路径 |
|------|------|------|
| 全局状态 | `provider`：`VaultSession` + `VaultRepository` | `lib/main.dart` |
| 元数据（salt/verifier） | Hive 明文存 base64 JSON；密钥不落盘 | `VaultMeta` + `VaultStorage.readMeta/writeMeta` |
| 条目密文 | 每条 AES-GCM 后再写入 Hive | `VaultRepository.saveEntry` / `_loadEntries` |
| 指纹包装密钥 | `flutter_secure_storage` | `BiometricKeyStore` |
| 后端 / 云 | **无** | 禁止新增网络请求 |
| 备份文件 | `.bsvault`（magic + version + salt + AES-GCM） | `BackupCodec`、`SettingsPage` 导出/导入 |

### 5. UI 与设计令牌

| 项 | 结论 | 证据 |
|----|------|------|
| 有 UI | 是 | Flutter Material 3 |
| 组件库 | 无第三方 UI kit；原生 Material | `lib/features/**` |
| 设计令牌 | `AppTheme` 常量色 | `lib/ui/theme/app_theme.dart` |
| 主色 | `ink #1A1C1E`、`paper #F2EFE8`、`accent #0F6B5C`、`danger #9B2C2C`、`line #D8D2C4` | 同上 |
| 字体 | `Segoe UI`（主题内） | `AppTheme.light` |

### 6. 质量与提交约束

| 项 | 状态 |
|----|------|
| flutter_test | 有（密码生成、加解密/备份 round-trip、smoke） |
| pre-commit | 无 |
| CI | 无 |
| 格式化 | `dart format`（未强制脚本） |
| Release 签名 | 当前 `signingConfigs.debug`（个人本地安装） | `android/app/build.gradle.kts` |

### 7. 建议 modules 列表（`docs/architecture/modules/`）

| 文件 | 域 | 根路径 |
|------|-----|--------|
| `crypto-vault.md` | PBKDF2 / AES-GCM / verifier | `lib/core/crypto/vault_crypto.dart` |
| `session-lock.md` | 内存密钥与后台锁定 | `lib/core/security/vault_session.dart` |
| `biometric.md` | 指纹解锁与 Keystore | `lib/core/security/biometric_key_store.dart` |
| `vault-repository.md` | 保险库业务入口 | `lib/data/repositories/vault_repository.dart` |
| `hive-storage.md` | 本地 Hive 布局 | `lib/data/local/vault_storage.dart` |
| `backup-bsvault.md` | `.bsvault` 编解码与导入覆盖 | `lib/core/crypto/backup_codec.dart`、`lib/features/settings/settings_page.dart` |
| `password-generator.md` | 密码生成器 | `lib/core/crypto/password_generator.dart`、`lib/features/generator/` |
| `ui-navigation.md` | Setup/Unlock/Home 门控 | `lib/app.dart`、`lib/features/` |

### 8. 建议 infrastructure 层（`docs/architecture/infrastructure/`）

| 文件 | 层 | 根路径 |
|------|-----|--------|
| `flutter-android.md` | Android 宿主、权限、minSdk | `android/app/build.gradle.kts`、`AndroidManifest.xml` |
| `offline-policy.md` | 去 INTERNET、无遥测 | Manifest `tools:node="remove"` |
| `provider-wiring.md` | 依赖注入与 ChangeNotifier | `lib/main.dart` |
| `build-release.md` | APK 构建与产物路径 | `README.md`、`flutter build apk` |
| `harmony-install.md` | 兼容层 / 卓易通安装说明 | `README.md` |

### 9. Skill 决策表（本仓）

| 改动类型 | 高频 | 证据 | skill-id |
|----------|------|------|----------|
| 改加密 / 密钥派生 | 高 | `vault_crypto.dart` | `crypto-change` |
| 改条目 CRUD / 仓库 | 高 | `vault_repository.dart` | `vault-feature` |
| 改解锁 / 主密码流程 | 高 | `features/unlock/` | `auth-unlock` |
| 改指纹 | 中 | `biometric_key_store.dart` | `biometric` |
| 改备份格式 | 中 | `backup_codec.dart` | `backup-format` |
| 改密码生成器 | 中 | `password_generator.dart` | `password-generator` |
| 改 Android 权限/宿主 | 中 | `android/` | `android-platform` |
| 写/改测试 | 中 | `test/` | `flutter-test` |
| Review 简化 | 是 | 通用 | `code-simplifier` |
| 纯血鸿蒙 HAP 迁移 | 低（规划中） | 用户设备鸿蒙 6.1 | 暂不建 skill；见 architecture 备注 |

### 10. Agent 配置落点（Cursor）

| 资产 | 路径 |
|------|------|
| Agent 入口 | `AGENTS.md`（待建） |
| 项目 Rules | `.cursor/rules/`（待建） |
| 工作流 Rule | `.cursor/rules/plan.mdc`、`.cursor/rules/review-and-simplify.mdc` |
| 项目 Skills | `.cursor/skills/<skill-id>/SKILL.md` |
| 过渡上下文 | `PROJECT_CONTEXT.md`（待建） |
| MCP | **无**；禁止为业务连云 MCP |

### 11. 与标准信息架构 diff

| 项 | 状态 |
|----|------|
| `AGENTS.md` | 缺失 → 待建 |
| `docs/architecture/` | 缺失 → 待建 |
| `docs/common-errors/` | 缺失 → 待建 |
| `.cursor/rules/` | 缺失 → 待建 |
| `.cursor/skills/` | 缺失 → 待建 |
| `DESIGN.md` | 缺失 → 待建（从 `app_theme.dart` 提取） |
| `README.md` AI 小节 | 缺失 → 待追加 |
| `PROJECT_CONTEXT.md` | 缺失 → 待建 |
| 业务源码 | 已有，**harness 任务不改** `lib/` 业务逻辑（除非另下开发任务） |

### 12. 关键真实踩坑（写入 common-errors 候选）

| id | 标题 | 关联 |
|----|------|------|
| harmony-next-no-apk | 纯血鸿蒙 5/6 无法系统直装 APK | `README.md`；需卓易通或原生 HAP |
| local-auth-activity | 指纹需 `FlutterFragmentActivity` | `MainActivity.kt` |
| session-memory-clear | Session 锁须清空仓库明文列表 | `VaultRepository._onSessionChanged` |
| ndk-plugin-mismatch | 插件要求 NDK 27 | `android/app/build.gradle.kts` `ndkVersion` |
| internet-stripped | 依赖勿再引入需网络权限的插件 | Manifest `INTERNET` remove |
| master-password-irrecoverable | 主密码不可找回 | `SetupPage` 文案 / 产品约束 |

---

## 提示词正文（复制从此处开始）

```markdown
# 任务：为 Black Secret 仓库搭建 Cursor AI Coding Harness

你是资深软件工程 + AI 工程 agent。在**当前仓库根目录**（Black Secret）搭建一套给 **Cursor Agent** 用的 harness。

目标：后续 Agent 能稳定完成「理解离线密码库 → 出方案 → 按安全/离线规范改代码 → review/简化 → flutter analyze + test（必要时 build apk）验证」。

**本仓预填侦察结论见 `cursor-harness-bootstrap-prompt.md` 的 Phase 0 章节；冲突时以代码为准。**

---

## A. 硬约束

1. **只写本仓可验证事实**。关键结论必须带真实路径。禁止编造 API、云同步、未有脚本。
2. **禁止迁移他仓细节**。不得出现 WebSite_Demo、Test Tools Hub、FastAPI、Vue 等与本仓无关内容。
3. **通用知识不入库**。只写本仓非默认、易踩坑点（指纹 Activity、纯血鸿蒙装 APK、Session 锁清明文、NDK 版本等）。
4. **分层不重复**（见 B）。详规进 `docs/architecture/`；`AGENTS.md` 保持短。
5. **密钥不入库**。禁止提交主密码示例库、真机备份、keystore 明文口令；文档不写真实盐/密钥。
6. **未认可前不改业务源码**。本任务只允许创建/更新 harness 文档、`.cursor/rules/`、`.cursor/skills/`、`AGENTS.md`、`docs/`、`README` AI 小节。
7. **离线原则**：禁止为业务引入网络依赖、遥测、云盘同步。
8. **输出语言**：正文中文；路径、命令保持原样。
9. **分阶段交付**（D 节）。用户说「连续执行」则 Phase 0 后自动推进。

---

## B. Cursor 标准信息架构（本仓）

```
Black Secret/
├── AGENTS.md                      # Agent 入口（短、可执行）
├── DESIGN.md                      # UI 设计令牌 + 组件优先级
├── README.md                      # 人类入口 + 短「AI 开发」小节
├── PROJECT_CONTEXT.md             # 对话快速 @ 上下文（链到 AGENTS）
├── cursor-harness-bootstrap-prompt.md  # 本文件：脚手架说明
├── .cursor/
│   ├── rules/
│   │   ├── project.mdc            # 项目总规则
│   │   ├── plan.mdc               # 规划工作流
│   │   └── review-and-simplify.mdc
│   └── skills/
│       ├── crypto-change/SKILL.md
│       ├── vault-feature/SKILL.md
│       ├── auth-unlock/SKILL.md
│       ├── biometric/SKILL.md
│       ├── backup-format/SKILL.md
│       ├── password-generator/SKILL.md
│       ├── android-platform/SKILL.md
│       ├── flutter-test/SKILL.md
│       └── code-simplifier/SKILL.md
├── docs/
│   ├── architecture/
│   │   ├── README.md
│   │   ├── modules/               # 见 Phase 0 §7
│   │   └── infrastructure/        # 见 Phase 0 §8
│   └── common-errors/
│       ├── README.md
│       └── offline-android.md     # 鸿蒙/指纹/NDK/权限等
└── （现有业务目录 lib/ android/ test/ 不动）
```

### B.1 Cursor Rules 写法

`.cursor/rules/*.mdc` 示例头：

```yaml
---
description: 修改加密或密钥派生时的安全约束
globs: lib/core/crypto/**, lib/data/repositories/vault_repository.dart
alwaysApply: false
---
```

- `project.mdc`：命令、禁止事项、文档地图、链接 `AGENTS.md`
- `plan.mdc`：规划工作流（见 C.7）
- `review-and-simplify.mdc`：review 工作流

### B.2 分层职责

| 层 | 职责 | Cursor 中如何用 |
|----|------|-----------------|
| `AGENTS.md` | 命令、约定、索引 | 默认 `@AGENTS.md` |
| `PROJECT_CONTEXT.md` | 对话续接摘要 | `@PROJECT_CONTEXT.md` 开新对话 |
| `docs/architecture/` | 架构详解 | 改加密/备份/平台前 `@docs/architecture/...` |
| `DESIGN.md` | 色板、页面优先级 | 改 UI 前 `@DESIGN.md` |
| `.cursor/skills/` | 场景规范 | Agent 自动匹配或 `@skill` |
| `.cursor/rules/` | 工作流 / globs 规则 | Plan、Review 或文件级约束 |
| `docs/common-errors/` | 踩坑库 | 开发前 / review 对照 |

---

## C. 本仓固定模板要点

### C.1 `AGENTS.md` 必须包含的真实命令

```markdown
## 命令
- 依赖：`flutter pub get`
- 分析：`flutter analyze`
- 测试：`flutter test`
- 运行：`flutter run`
- Release APK：`flutter build apk --release`
- 产物：`build/app/outputs/flutter-apk/app-release.apk`
- 勿编造未存在的 npm/pip/dev.ps1 脚本
```

可选镜像（文档注明，不强制）：

```powershell
$env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
```

### C.2 架构入口（非显而易见）

- 启动与 DI：`lib/main.dart`（Storage → Session → Repository → Provider）
- 门控导航：`lib/app.dart` `_RootGate`
- 一切业务经：`VaultRepository`（勿在 UI 直接写 Hive/加密）
- 条目加密：明文 JSON → `VaultCrypto.encryptUtf8` → Hive；Hive 本身**不**充当明文库
- 主密码校验：`salt` + `verifier`（HMAC），非明文存密码
- 指纹：包装 `vaultKey` 到 secure storage；不能替代主密码找回
- Android：`FlutterFragmentActivity`；`INTERNET` 被 remove；`minSdk >= 23`

### C.3 安全与数据约定

- **禁止**：网络权限、云同步、明文日志密码、把 `vaultKey` 写 SharedPreferences
- 锁定：`VaultSession.lock()` 后内存密钥清空；Repository 须同步清空 `_entries`
- 备份：`.bsvault` 独立 salt；导入默认覆盖且需二次确认（`SettingsPage`）
- 改主密码：必须用新密钥重加密全部条目（`changeMasterPassword`）
- 备份格式变更：必须递增 version 并写兼容策略

### C.4 `DESIGN.md` 提取来源

从 `lib/ui/theme/app_theme.dart`：

- `ink #1A1C1E`、`paper #F2EFE8`、`accent #0F6B5C`、`accentMuted #2A9D8F`、`danger #9B2C2C`、`line #D8D2C4`
- 页面优先级：Unlock/Setup → Home 列表 → EntryEdit → Generator sheet → Settings
- 勿引入未在 `pubspec.yaml` 声明的 UI 库；避免默认「紫色 AI 风」

### C.5 `docs/common-errors/` 首批真实条目（禁止编造）

| id | 标题 | 关联 |
|----|------|------|
| harmony-next-no-apk | 纯血鸿蒙无法系统直装 APK | `README.md` |
| zhuoyitong-sideload | 鸿蒙 6.x 可用卓易通侧载 APK | 用户场景 |
| local-auth-activity | 指纹需 FragmentActivity | `MainActivity.kt` |
| session-memory-clear | 锁库须清条目明文 | `vault_repository.dart` |
| ndk-plugin-mismatch | NDK 版本与插件不一致 | `build.gradle.kts` |
| internet-stripped | 勿加需 INTERNET 的插件 | `AndroidManifest.xml` |

### C.6 Skill 清单（本仓）

| skill-id | 何时使用 |
|----------|----------|
| `crypto-change` | 改 PBKDF2/AES-GCM/verifier |
| `vault-feature` | 改仓库 CRUD、搜索、清空 |
| `auth-unlock` | Setup/Unlock/改主密码 UI 与流程 |
| `biometric` | 开闭指纹、Keystore 包装密钥 |
| `backup-format` | `.bsvault` 编解码、导入导出 |
| `password-generator` | 生成器选项与字符池 |
| `android-platform` | Manifest、gradle、签名、权限 |
| `flutter-test` | 写/改 `test/` |
| `code-simplifier` | review 阶段简化 diff |

每个 `SKILL.md` 须含 YAML front matter（`name`、`description`）及本仓真实路径示例。

### C.7 Cursor 工作流 Rules

**`.cursor/rules/plan.mdc`**：

- 输入：需求描述；可 `@PROJECT_CONTEXT.md`
- 流程：澄清 → 读 architecture/skills → 影响面（尤其加密/备份兼容）→ 方案 → 任务分解 → 风险 → 验证（`flutter analyze` + `flutter test`；动 Android 则考虑 `build apk`）
- **硬约束：用户认可前禁止改代码**
- 产出章节：概述 / 影响面 / 数据与密钥流 / UI / 任务 / 风险 / 验证 / 请确认

**`.cursor/rules/review-and-simplify.mdc`**：

- 范围：当前分支 diff 或用户指定文件
- 流程：列文件 → `flutter analyze` → `flutter test` → 对照 common-errors → `@code-simplifier` → 报告 → 简化 → 复验
- 硬约束：不扩 scope；不引入网络；不削弱加密

### C.8 README「AI 开发」小节（待追加，保持短）

```markdown
## AI 开发

- Agent 入口：[AGENTS.md](AGENTS.md) · 对话上下文：[PROJECT_CONTEXT.md](PROJECT_CONTEXT.md)
- 架构：[docs/architecture/README.md](docs/architecture/README.md) · 踩坑：[docs/common-errors/README.md](docs/common-errors/README.md)
- Cursor：`.cursor/rules/`（plan / review）· `.cursor/skills/`
- 工作流：Agent 中按 plan 规则出方案 → 确认后实现 → review-and-simplify 收尾
- 约束：完全离线；改加密/备份格式须保持兼容或明确迁移
```

### C.9 MCP

本仓 **无项目级 MCP 要求**。禁止把主密码库或备份路径接到云端 MCP。

---

## D. 执行阶段

### Phase 0 — 侦察

**已完成**：见本文件「Phase 0 侦察报告」。Agent 执行时快速核对代码是否有变，输出 diff 后**停止等待确认**（除非用户已说「连续执行」）。

### Phase 1 — 骨架

创建：

- `AGENTS.md`（骨架 + 链接）
- `.cursor/rules/project.mdc`、`plan.mdc`、`review-and-simplify.mdc`
- `docs/architecture/README.md` 占位
- `docs/common-errors/README.md` 骨架
- `PROJECT_CONTEXT.md` 短版
- README「AI 开发」小节

**不改** `lib/`、`android/` 业务实现。

交付文件列表 → 等人确认。

### Phase 2 — 架构正文

- 补全 `docs/architecture/README.md`
- 写入 `modules/*`、`infrastructure/*`（路径见 Phase 0 §7、§8）
- 表格含真实路径；画清「主密码 → vaultKey → 条目密文」流

### Phase 3 — Skills + DESIGN

- 写入 `.cursor/skills/*/SKILL.md`（9 个）
- 写入 `DESIGN.md`（从 `app_theme.dart` 提取）

### Phase 4 — Errors 收口 + 自检

- `docs/common-errors/offline-android.md` 等真实条目
- 跑 E 节自检清单
- 输出《Harness 交付清单》

---

## E. 自检清单

- [ ] 符合 B 节 Cursor 信息架构；无 OpenCode 专属路径残留
- [ ] `AGENTS.md` 命令与 `pubspec.yaml` / README 一致
- [ ] 无密钥明文；无示例主密码库入库
- [ ] Skills 含本仓真实路径（如 `lib/core/crypto/vault_crypto.dart`）
- [ ] common-errors 无编造；至少含鸿蒙装包、FragmentActivity、Session 清明文
- [ ] plan/review rules 含「未认可不改代码」
- [ ] 强调离线：禁止 INTERNET / 云同步
- [ ] 未修改业务源码（harness 任务范围内）

---

## F. 文风

1. 结论先行；表格优于长文。
2. 路径反引号；跨文相对链接。
3. 正例/反例成对（如：漏清 `_entries` → 锁定后列表仍可见明文）。
4. 禁止模糊措辞。

---

## G. 开始

立即执行 **Phase 1（骨架）**——Phase 0 已在本文件预填。

若用户未说「连续执行」，Phase 1 完成后**停止并列出文件清单等待确认**。
```

---

## 附录：与现有文档的关系

| 文件 | harness 落地后角色 |
|------|-------------------|
| `README.md` | 人类快速上手（构建/鸿蒙/安全）+ AI 小节索引 |
| `PROJECT_CONTEXT.md` | 轻量对话续接（里程碑、门控流、@ 指令） |
| `AGENTS.md` | Agent 主入口（命令、离线约束、地图） |
| `cursor-harness-bootstrap-prompt.md` | 本文件；一次性脚手架说明，完成后可归档 |
| `lib/` `android/` | 业务实现；harness 任务默认不改 |

---

## 附录：本仓验证命令速查

```powershell
cd "e:\PythonProject\Black Secret"

# 可选国内镜像
$env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"

flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

产物：`build\app\outputs\flutter-apk\app-release.apk`

鸿蒙 6.1：系统无法直装 APK；可用**卓易通**侧载，或后续做 ArkTS 原生 HAP。
