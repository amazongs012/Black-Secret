# build-release

## 命令

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## 产物

`build/app/outputs/flutter-apk/app-release.apk`

## 环境

- Flutter ≥ 3.3、JDK 17、Android SDK（platform/build-tools）
- `android/local.properties` 含 `sdk.dir`、`flutter.sdk`（本地文件，勿提交密钥）

可选镜像见 `AGENTS.md` / `README.md`。
