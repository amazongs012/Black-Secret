# flutter-android

## 路径

- `android/app/build.gradle.kts` — `applicationId`/`namespace` = `com.blacksecret.vault`，`minSdk = maxOf(23, flutter.minSdkVersion)`，`ndkVersion = "27.0.12077973"`
- `android/app/src/main/AndroidManifest.xml` — 标签「Black Secret」、`USE_BIOMETRIC`、`INTERNET` remove
- `android/app/src/main/kotlin/com/blacksecret/vault/MainActivity.kt` — `FlutterFragmentActivity`
- Release 暂用 debug signing（个人侧载）

## 注意

插件升级后若提示 NDK 版本，取最高兼容版本写入 `ndkVersion`。
