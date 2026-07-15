---
name: android-platform
description: 修改 Android Manifest、Gradle、权限、签名宿主时使用。保持离线与指纹可用。
---

# android-platform

## 何时用

权限、applicationId、NDK、Activity 基类、构建配置。

## 步骤

1. 读 `@docs/architecture/infrastructure/flutter-android.md`、`offline-policy.md`
2. 保持 `INTERNET` remove；保留 `USE_BIOMETRIC`
3. Activity = `FlutterFragmentActivity`
4. NDK 取插件要求最高版本
5. `flutter build apk --release` 验证

## 关键路径

`android/app/build.gradle.kts`、`android/app/src/main/AndroidManifest.xml`、`MainActivity.kt`
