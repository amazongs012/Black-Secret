# Harness 交付清单

生成时间：连续执行 Phase 1→4 完成。

## 自检（对应脚手架 E 节）

- [x] Cursor 信息架构齐备；无 `.opencode/` 残留
- [x] `AGENTS.md` 含命令、约束、文档地图
- [x] 命令与 `pubspec.yaml` / `README.md` 一致（flutter 系列）
- [x] 无密钥明文入库
- [x] Skills 含本仓真实路径
- [x] common-errors 为真实条目（鸿蒙/指纹/Session/NDK/INTERNET/主密码）
- [x] plan / review rules 含「认可前不改代码」/ 不扩 scope
- [x] 强调离线
- [x] 未改业务 `lib/` / `android/` 实现（仅文档与 harness）

## 文件清单

### 根文档

- `AGENTS.md`
- `PROJECT_CONTEXT.md`
- `DESIGN.md`
- `README.md`（追加 AI 开发）
- `cursor-harness-bootstrap-prompt.md`（已有）

### Cursor

- `.cursor/rules/project.mdc`
- `.cursor/rules/plan.mdc`
- `.cursor/rules/review-and-simplify.mdc`
- `.cursor/skills/crypto-change/SKILL.md`
- `.cursor/skills/vault-feature/SKILL.md`
- `.cursor/skills/auth-unlock/SKILL.md`
- `.cursor/skills/biometric/SKILL.md`
- `.cursor/skills/backup-format/SKILL.md`
- `.cursor/skills/password-generator/SKILL.md`
- `.cursor/skills/android-platform/SKILL.md`
- `.cursor/skills/flutter-test/SKILL.md`
- `.cursor/skills/code-simplifier/SKILL.md`

### docs

- `docs/architecture/README.md`
- `docs/architecture/modules/*.md`（8）
- `docs/architecture/infrastructure/*.md`（5）
- `docs/common-errors/README.md`
- `docs/common-errors/offline-android.md`
- `docs/HARNESS_DELIVERY.md`（本清单）

## 后续 Agent 用法

1. 新对话 `@AGENTS.md` + `@PROJECT_CONTEXT.md`
2. 复杂需求：按 `.cursor/rules/plan.mdc` 出方案，确认后再改代码
3. 收尾：`.cursor/rules/review-and-simplify.mdc` + `flutter analyze` / `flutter test`
