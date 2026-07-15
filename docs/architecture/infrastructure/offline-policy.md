# offline-policy

## 目标

应用不访问网络。

## 实现

- Manifest 主/debug/profile：`INTERNET` + `tools:node="remove"`
- `allowBackup=false`、`usesCleartextTraffic=false`
- `pubspec` 无 http/dio 等网络客户端

## 禁止

新增依赖前检查是否强制网络权限或后台上报。备份仅本地文件 / 系统分享面板，不指向云 API。
