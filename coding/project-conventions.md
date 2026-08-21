---
description: Flutter 工程约定 — 依赖钉版本、常量代替 enum、防抖、文案进 AppStrings
globs: lib/**/*.dart,pubspec.yaml
alwaysApply: true
---

# Flutter 工程约定

> 通用规则。包名、品牌、是否混淆 API **按新项目改**，不要沿用旧包名。

## 语言

- **禁止 `enum`**：用 `abstract final class` + `static const` 代替。
- 示例：`NetworkMode.real` / `NetworkMode.mock`。

## 第三方依赖

- **版本号写死**，禁止 `^`（`http: 1.4.0`，不要 `^1.4.0`）。
- 优先官方 / 海外主流库（Flutter Team、dart-lang、Google）。
- `pubspec.yaml` 建议每条注释：包名、固定版本、用途。
- HTTP：官方 `http`，见 `network.md`。
- 能用 SDK / Platform Channel 解决的，不为此引入新三方库。

## 文案

- 全部用户可见文字进 `lib/core/l10n/app_strings.dart`（见 `app-strings.md`）。
- 只保留一种产品语言（以 Figma / 市场为准）。
- Widget / Page / Controller 禁止硬编码用户可见字符串。

## 点击防抖

- 交互按钮使用 Guarded 系列（默认 **1 秒**内忽略重复点击；异步未完成加锁）。
- 优先 `GuardedInkWell` / `GuardedTap` / `GuardedElevatedButton`。

## 网络 / Mock

- Mock 与 Real 用 `--dart-define` 或配置开关，**release 禁止带 Mock 入口**。
- 结构：`ApiClient` + `ApiConfig` + 模块 `*_api.dart`。
- **仅当后端混淆 path/key 时**启用 `api-obfuscation.md`。

## Android（Dart 侧）

- `minSdk` / `targetSdk` 见 `android-conventions.md`。
- Debug / 测试包使用独立 `applicationId`（suffix `.test`），与正式包区分。

## 注释

- 不要在新项目仓库写其他产品名（对齐行为只写本项目类名、Figma node、本接口 path）。
