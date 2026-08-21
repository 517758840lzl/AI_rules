---
description: Flutter Android 项目 iOS 适配步骤 SOP（平台隔离，不改 Android 业务）
globs: ios/**/*,pubspec.yaml,lib/**/platform_service.dart,lib/**/upload_platform_support.dart
alwaysApply: false
---

# Flutter 项目 iOS 适配 SOP

> 适用：已有 Android 跑通的 Flutter 项目，新增 iOS 发版能力。  
> 原则：**只加 iOS 能力 / 做平台隔离，不改 Android 业务逻辑。**

---

## 0. 开始前（5 分钟）

```bash
git checkout -b feature/ios-adapt
git log -1 --oneline   # 记录基线 commit，后面 diff 对照
flutter doctor
flutter pub get
flutter build apk --debug   # 确认 Android 仍能通过
```

**验证：** 基线 commit 的 APK 能编过。后续每阶段结束再编一次。

---

## 1. 摸底：列出 Android-only 能力（30 分钟）

```bash
rg -l "READ_SMS|QUERY_ALL_PACKAGES|READ_CALL_LOG|MethodChannel" lib/ android/
rg "defaultTargetPlatform|Platform.isAndroid|Platform.isIOS" lib/
cat android/app/src/main/AndroidManifest.xml
cat pubspec.yaml
```

**输出一张表（自己填）：**

| 能力 | 文件 | Android | iOS 策略 |
|------|------|---------|----------|
| 读短信 | | ✅ | 跳过 |
| App 列表 | | ✅ | 跳过 |
| 相机 | | ✅ | 插件 + 权限文案 |
| 定位 | | ✅ | 插件/Channel + 权限文案 |
| 人脸检测 | | ✅ | Vision（iOS）/ 原方案（Android） |
| … | | | |

**验证：** 仅文档，不改代码。

---

## 2. 加平台开关（必做，约 1 小时）

**新建** `lib/services/upload_data/upload_platform_support.dart`（路径可自定，全项目统一引用）：

```dart
import 'package:flutter/foundation.dart';

abstract final class UploadPlatformSupport {
  UploadPlatformSupport._();

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.ios;

  // 按摸底表加开关
  static bool get supportsSms => isAndroid;
  static bool get supportsAppList => isAndroid;
}
```

**把所有 Android-only 调用包起来：**

```dart
if (UploadPlatformSupport.supportsSms) {
  // 原 Android 逻辑，一字不改
}
```

**验证：**

```bash
flutter analyze lib/
flutter build apk --debug
flutter build ios --no-codesign    # 首次可能失败，下一阶段修
git diff lib/                      # 确认只有 if 包裹，无业务逻辑改动
```

**不影响业务：** Android 分支代码保持原样，仅多一层 `if (isAndroid)`。

---

## 3. iOS 工程初始化（约 1 小时）

```bash
# 若无 ios/ 目录
flutter create . --platforms=ios

# Podfile 第一行（与 Xcode 一致，建议 14.0）
#   platform :ios, '14.0'
# project.pbxproj 里 IPHONEOS_DEPLOYMENT_TARGET = 14.0

cd ios && pod install && cd ..
flutter build ios --no-codesign
```

**验证：**

```bash
flutter build ios --no-codesign   # exit 0
flutter build apk --debug         # 仍过
```

**不影响业务：** 只动 `ios/`，不动 `lib/` 业务。

---

## 4. Info.plist 权限文案（约 30 分钟）

**只加实际会用的 Key**（`ios/Runner/Info.plist`）：

| 用了什么 | 加什么 Key |
|----------|-----------|
| 相机拍照 | `NSCameraUsageDescription` |
| 使用时定位 | `NSLocationWhenInUseUsageDescription` |
| 粗略定位 | `NSLocationDefaultAccuracyReduced` = true |
| 跳 WhatsApp/电话 | `LSApplicationQueriesSchemes` |
| HTTPS + 标准 AES | `ITSAppUsesNonExemptEncryption` = false |
| PHPicker 选图 | **不加** `NSPhotoLibraryUsageDescription` |
| CNContactPicker | **不加** `NSContactsUsageDescription` |

**验证：**

```bash
plutil -p ios/Runner/Info.plist | rg "UsageDescription|ITSApp"
```

真机：走到对应页面，系统弹窗文案与 plist 一致。

---

## 5. 原生 Channel：缺什么补什么（1～3 天）

| 需求 | 优先方案 | 避免 |
|------|----------|------|
| 相机 | `camera` 插件 | 不要重写整套相机 |
| 相册选图 | iOS `PHPicker` | 不要用需相册权限的 API |
| 联系人 | `CNContactPickerViewController` | 不要批量读通讯录 |
| 人脸检测 iOS | Apple Vision | 不要上 ML Kit（体积大） |
| 拨号/外链 | `url_launcher` 或薄 Channel | — |

**文件约定：**

```
ios/Runner/AppDelegate.swift       # 注册入口
ios/Runner/XxxHelper.swift         # 具体实现
lib/services/platform_service.dart # Dart 统一调用
```

**Dart 侧防误调：**

```dart
static bool get isSupported => !kIsWeb && Platform.isIOS; // 或 isAndroid
if (!isSupported) return null;
```

**逐项验证：**

| Channel | iOS 验证 | Android 回归 |
|---------|----------|--------------|
| 相机 | KYC 拍照 | 同流程拍照 |
| 定位 | 拒绝后业务可继续；同意后有坐标 | 定位仍正常 |
| 联系人 | Picker 选一条 | 原逻辑 |
| Vision 人脸 | 活体检测 | 原 ML Kit 路径 |

```bash
flutter build ios --no-codesign
flutter build apk --debug
```

---

## 6. 插件清理（约 1 小时）

**顺序：**

1. 从 `pubspec.yaml` 移除 iOS 不需要的插件  
2. `flutter pub get`  
3. `cd ios && pod install && cd ..`  
4. 更新 `ios/Runner/GeneratedPluginRegistrant.swift`（见步骤 7）  
5. 删除 iOS 专用 stub（如 `local_pods`、ML Kit）

**典型可删（确认 Android 也不用后再删）：**

- `google_mlkit_*`（iOS 已改 Vision）
- `in_app_review`、`talker_*`（发版不需要时）
- `webview_flutter_android`

**验证：**

```bash
flutter analyze
flutter build ios --no-codesign
flutter build apk --debug
```

**不影响业务：** Android 仍用的插件绝不删。

---

## 7. GeneratedPluginRegistrant 改 Swift（约 30 分钟）

1. 新建 `ios/Runner/GeneratedPluginRegistrant.swift`（按当前插件列表手写）  
2. `project.pbxproj` 加入 Sources，去掉 OC `.m/.h` 引用  
3. 删 `Runner-Bridging-Header.h`（若无其它 OC 依赖）  
4. `ios/.gitignore` 继续 ignore 自动生成的 `.m/.h`

**验证：**

```bash
flutter build ios --no-codesign
# 启动 App：相机、WebView、AppsFlyer 等插件正常
```

**维护：** `pubspec` 增删插件后，**手动同步** `GeneratedPluginRegistrant.swift`。

---

## 8. 权限 UX：业务页按需申请（约 1 天）

| 权限 | 触发页面 | 方式 |
|------|----------|------|
| 相机 | 身份证 / 人脸页 | 系统弹窗 + 可选引导 Sheet |
| 定位 | 个人信息页 | 系统弹窗 + 可选引导 Sheet |
| 隐私同意 | 登录页 | 协议 Checkbox |

**可删除（若存在）：**

- 独立 `PermissionPage` 路由  
- iOS 不会触发的 SMS / App 列表说明文案  

**验证：**

```
iOS 新装：
  Splash → 登录（勾选协议）→ 不弹相机/定位
  → KYC 才弹相机 → 个人信息才弹定位

Android：
  完整主路径与改前一致
```

---

## 9. 合规文件（约 1 小时）

### 9.1 Privacy Manifest

**文件：** `ios/Runner/PrivacyInfo.xcprivacy`  
**加入：** Runner target → Copy Bundle Resources

**最少包含：**

- `NSPrivacyTracking` = false  
- `NSPrivacyAccessedAPITypes`：UserDefaults (CA92.1)、FileTimestamp (C617.1, DDA9.1)  
- `NSPrivacyCollectedDataTypes`：按实际上报填（手机号、照片、位置、设备 ID 等）

### 9.2 加密声明

```xml
<key>ITSAppUsesNonExemptEncryption</key>
<false/>
```

**验证：**

```bash
flutter build ios --no-codesign
plutil -p build/ios/iphoneos/Runner.app/PrivacyInfo.xcprivacy
grep ITSApp ios/Runner/Info.plist
```

---

## 10. 发版前三处对齐（约 30 分钟）

| 项 | 位置 | 动作 |
|----|------|------|
| Bundle ID | `ios/Runner.xcodeproj/project.pbxproj` | 改成正式 ID（≠ `com.example.*`） |
| AppsFlyer App ID | `lib/core/config/app_constants.dart` 或环境变量 | App Store 数字 ID |
| 隐私政策 URL | `lib/core/config/privacy_policy_config.dart` | H5 内容与 iOS 采集一致 |

**验证：** Archive → Upload → Connect 无 Missing Compliance。

---

## 11. 每阶段回归（保证不影响原业务）

### Android（每阶段结束必跑）

```bash
flutter build apk --debug
# 手动：登录 → KYC → 个人信息 → 借款/还款
```

### iOS

```bash
flutter build ios --no-codesign
# 真机：同上 + 拒绝权限时不崩溃
```

### Diff 自检

```bash
git diff <基线commit> -- lib/
```

**允许：** 新增 `if (isAndroid/isIOS)`、新文件、权限 UI  
**不允许：** 改 API 路径、改登录/订单核心逻辑、改 Android 分支内部实现  

### 可选自动化

```bash
flutter analyze
flutter test
```

---

## 12. 构建失败速查

| 报错 | 处理 |
|------|------|
| PIF / Build Service 卡死 | `killall SWBBuildService; flutter clean; cd ios && pod install` |
| Pod 不同步 | `cd ios && pod install` |
| 插件找不到 | 检查 `GeneratedPluginRegistrant.swift` |
| ITMS-91053 | 补 `PrivacyInfo.xcprivacy` |
| Missing Compliance | 补 `ITSAppUsesNonExemptEncryption = false` |

---

## 13. 执行顺序总览

```
0.  建分支 + Android 基线编译通过
1.  摸底 Android-only 能力表
2.  加 UploadPlatformSupport + 包裹 Android-only 代码
3.  flutter create ios / pod install / 首次 iOS 编译
4.  Info.plist 权限 + 加密声明
5.  按表补 Swift Channel / Vision / PHPicker
6.  清理无用插件 + Swift Registrant
7.  权限改到业务页 + 删 PermissionPage
8.  PrivacyInfo.xcprivacy
9.  Bundle ID / AF App ID / 隐私政策
10. Android + iOS 全路径回归
11. 提审
```

---

## 14. 核心原则

1. **Android 代码原样保留**，只用 `if (isAndroid)` 包起来  
2. **iOS 新增** 放 `ios/Runner/`，不碰 `android/`  
3. **每步结束** 双编：`flutter build apk` + `flutter build ios`  
4. **主路径回归** 登录 → KYC → 借款，双端各走一遍  

---

## 附录：依赖管理速查

| 问题 | 答案 |
|------|------|
| Podfile 要手写每个库吗？ | 否，`flutter_install_all_ios_pods` 自动生成 |
| SPM 和 CocoaPods 并存？ | 是，多数插件 SPM，部分（如 AppsFlyer）仍 CocoaPods |
| `FlutterGeneratedPluginSwiftPackage` | `flutter pub get/build` 生成，位于 `ios/Flutter/ephemeral/` |
| iOS 不采集短信/App 列表 | 问卷与 Manifest 填「不收集」 |
