# 平台规则

Android / iOS / 网络混淆。

| 文件 | 说明 | 新项目 |
|------|------|--------|
| `android-conventions.md` | minSdk、targetSdk、applicationId | 必拷，改包名 |
| `ios-adaptation-sop.md` | Android 项目加 iOS | 计划上 iOS 再拷 |
| `api-obfuscation.md` | path / json key 混淆 | **仅后端真混淆时拷** |
| `proguard-rules.pro` | ML Kit R8 keep | 用 ML Kit 打 release 时拷到 android/app |

`android-conventions.md` 里的 applicationId 是占位符，拷完必改。
