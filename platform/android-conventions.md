---
description: Android 模块约定 — SDK、applicationId、ML Kit R8
globs: android/**/*
alwaysApply: false
---

# Android 模块约定

> 拷到新项目后把 **Application ID** 改成真实包名。

## SDK

- **`minSdk = 24`**
- **`targetSdk` 不低于 36**：`maxOf(36, flutter.targetSdkVersion)`
- **`compileSdk` 不低于 36**：`maxOf(36, flutter.compileSdkVersion)`

## Application ID

- **Release**：`<YOUR_APPLICATION_ID>`（如 `com.example.app`）
- **Debug / 测试**：独立 ID，例如 `applicationIdSuffix = ".test"`
- 不得用正式 ID 打测试包上架/联调混淆商店

## Kotlin

- **禁止** `object` 当业务单例
- **允许** `object` / `companion object` 只放常量（Channel 名、Request Code、SP Key）
- Activity / Service / Handler 用普通 **`class`**

## ML Kit / R8（人脸活体）

- Flutter release 默认 minify。用 `google_mlkit_face_detection` 时，把 `platform/proguard-rules.pro` 拷到 `android/app/proguard-rules.pro`
- 打 release 优先 **AGP 8.11.x**（不要用 9.x：R8 会裁坏 ML Kit，活体 `InputImage` NPE）
- 可选：`android.r8.strictFullModeForKeepRules=false`

## 原生优先

- 权限、设备信息等优先 **Android API + MethodChannel**
- 不为简单逻辑在 Android 层加额外 SDK
