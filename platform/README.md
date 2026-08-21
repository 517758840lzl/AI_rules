# 平台规则

Android / iOS / 网络层等平台相关约定。

| 文件 | 说明 |
|------|------|
| `android-conventions.md` | minSdk、targetSdk、applicationId |
| `ios-adaptation-sop.md` | Flutter 项目 iOS 适配 SOP |
| `api-obfuscation.md` | API path / 字段混淆匹配 |
| `proguard-rules.pro` | Android ProGuard 模板 |

## 复制到新项目

```bash
mkdir -p .cursor/rules
cp /Users/flynn/Desktop/rules/platform/android-conventions.md \
   /Users/flynn/Desktop/rules/platform/ios-adaptation-sop.md \
   /Users/flynn/Desktop/rules/platform/api-obfuscation.md \
  .cursor/rules/
# proguard 按 Android 工程路径自行拷贝
```
