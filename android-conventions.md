---
description: Kasa Android module conventions (Kotlin / Gradle)
globs: android/**/*
alwaysApply: true
---

# Android 模块约定

## SDK 版本

- **`minSdk = 24`**
- **`targetSdk` 不低于 36** — 使用 `maxOf(36, flutter.targetSdkVersion)` 与 Flutter 模板取较大值。
- **`compileSdk`** 同步不低于 36：`maxOf(36, flutter.compileSdkVersion)`。

## Application ID

- **Release / 正式**：`com.app.kasaloan`
- **Debug / 测试**：必须使用独立测试 ID，例如 `applicationIdSuffix = ".test"` → `com.app.kasaloan.test`。
- 不得在测试包与正式包共用同一 `applicationId` 做联调/上架。

## Kotlin 类风格

- **禁止** 用 `object` 声明业务逻辑单例类。
- **允许** 用 `object`（或 `companion object`）仅存放 **常量**（Channel 名、Request Code、SharedPreferences Key 等）。
- Activity / Service / Handler 等一律使用普通 **`class`**。

## ML Kit / R8（人脸活体）

- Flutter release 会开 minify。用 `google_mlkit_face_detection` 时，把本目录的 `proguard-rules.pro` 拷到新项目 `android/app/proguard-rules.pro`。
- 打 release 优先对齐能跑的包：**AGP 8.11.1**（不要用 9.x）。AGP 9 的 R8 会把 ML Kit 裁坏，活体 `InputImage` NPE。
- `android/gradle.properties` 可加：`android.r8.strictFullModeForKeepRules=false`。

## 原生优先

- 权限、设备能力等简单场景优先 **Android 原生 API + MethodChannel**，与 Active Loan 对齐。
- 不在 Android 层为简单逻辑引入额外三方 SDK。

## 常量集中（可选）

- 跨文件复用的 Android 常量可放在 `object XxxConstants { const val ... }` 中；业务类仍用普通 `class`。
