---
description: Kasa project coding conventions (Dart / Flutter)
globs: lib/**/*.dart,pubspec.yaml
alwaysApply: true
---

# Kasa 工程约定

## 语言特性

- **禁止 `enum`** — 用 `abstract final class` + `static const` 字符串/整型常量代替。
- 示例：`NetworkMode.real` / `NetworkMode.mock`；`PermissionCheckDialogResult.goToSettings`。

## 第三方依赖

- **版本号写死**，禁止 `^` 范围（如 `http: 1.4.0`，不要 `^1.4.0`）。
- **国外项目**：优先选用海外维护的主流库与 **官方库**（Flutter Team、dart-lang、Google 等），避免国内小众封装。
- 在 `pubspec.yaml` 每条依赖注释标明：**包名、固定版本、作者/维护方**。
- HTTP 使用官方 `http` 包，不用 Dio。
- **能原生实现的尽量原生**：简单能力优先 Flutter SDK / Platform Channel / Android/iOS 原生 API，不为此单独引入三方库。

## 文案

- 全部 UI 文案进 `lib/core/l10n/app_strings.dart`（见 app-strings 规则）。
- 只保留一种语言；暂无英文时用中文。
- Widget / Page / Provider 中禁止硬编码用户可见字符串。

## 点击防抖

- 交互按钮使用 [TapGuard]（默认 **1 秒**内忽略重复点击，异步未完成时加锁）。
- 优先用 [GuardedInkWell] / [GuardedTap]；主 CTA 已在 [KasaPrimaryButton] 内置。

## 注释与文档

- **禁止在仓库内出现 `PeakLoan` 名称**（含代码注释、规则、README、提交说明）；对齐行为只写 Kasa 自身类名、Figma node、接口 path，不写外部参考项目名。

## 网络 / Mock

- Mock / Real 切换：`--dart-define=NETWORK_MODE=mock` 或 `MockConfig` 按功能开关。
- 网络层结构对齐 Active Loan：`ApiClient` + `ApiConfig` + 按域 `*Api` + Riverpod providers。
- **API 混淆**：见 `api-obfuscation.mdc` — 业务判断用 `code`，提交用接口 `apiKey`。

## Android（Dart 侧须知）

- `minSdk` **24**，`targetSdk` **不低于 36** — 详见 `android-conventions.mdc`。
- Debug / 测试包使用独立 `applicationId`（如 `com.app.kasaloan.test`），与正式包区分。
