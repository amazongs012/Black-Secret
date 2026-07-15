# offline-android — 真实踩坑

## harmony-next-no-apk

**现象**：鸿蒙 5/6.x 点击 APK 提示不兼容或无法安装。  
**原因**：纯血鸿蒙无 AOSP 兼容层。  
**处理**：用卓易通侧载，或开发原生 HAP。见 `docs/architecture/infrastructure/harmony-install.md`。

## zhuoyitong-sideload

**现象**：系统装不了，但需要跑现有 Flutter APK。  
**处理**：应用市场安装卓易通 → 用卓易通打开 `app-release.apk`。指纹可能不可用，保留主密码。

## local-auth-activity

**现象**：指纹调用失败或无弹窗。  
**原因**：`MainActivity` 未继承 `FlutterFragmentActivity`。  
**处理**：`android/app/src/main/kotlin/com/blacksecret/vault/MainActivity.kt` 使用 `FlutterFragmentActivity`。

## session-memory-clear

**现象**：锁定后仍能从内存读到条目密码。  
**原因**：只调用 `VaultSession.lock()` 未清空 Repository `_entries`。  
**处理**：保持 `VaultRepository` 对 Session 的 listener（`_onSessionChanged`）。

## ndk-plugin-mismatch

**现象**：构建警告/失败，插件要求 NDK 27.x，工程为 26.x。  
**处理**：`android/app/build.gradle.kts` 设 `ndkVersion = "27.0.12077973"`（或插件要求的最高版本）。

## internet-stripped

**现象**：合并后 APK 又带上网络权限。  
**原因**：依赖 Manifest 合并引入 `INTERNET`。  
**处理**：主/debug/profile Manifest 保留 `INTERNET` + `tools:node="remove"`；新增插件前检查。

## master-password-irrecoverable

**现象**：用户忘记主密码要求「找回」。  
**处理**：产品上不可找回；只能 wipe 重建。禁止实现「安全问题后门」弱化加密。
