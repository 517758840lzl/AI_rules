---
description: Flutter UI Design Token 规范 — 颜色/间距/字号/圆角/阴影，禁止 magic number
globs: lib/core/theme/**,lib/**/*.dart
alwaysApply: false
---

# Design Token 规范

所有 UI 数值必须来自 Token + `figmaSp(context, tokenValue)`。  
**Widget 里出现裸数字 = 违规**（0 除外）。

---

## 1. 文件职责

| 文件 | 内容 |
|------|------|
| `app_colors.dart` | 色值常量、渐变 |
| `app_spacing.dart` | 间距 scale + 页面级常量 |
| `app_typography.dart` | TextStyle 工厂（接收 BuildContext） |
| `app_radius.dart` | 圆角 |
| `app_shadows.dart` | BoxShadow 预设（对齐 Figma drop-shadow） |
| `figma_scale.dart` | `figmaSp` / `figmaSpCrisp` |

---

## 2. app_colors.dart

### 2.1 命名规则

```
语义名：primary, textPrimary, textMuted, error, pageBackground
模块名：homeWalletCardBg, loanConfirmCardBorder（仅语义色不够用时）
```

### 2.2 结构模板

```dart
import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF00897B);
  static const primaryDark = Color(0xFF00685D);

  // Surfaces
  static const pageBackground = Color(0xFFF9F9F9);
  static const cardBackground = Color(0xFFFFFFFF);

  // Text
  static const textPrimary = Color(0xFF1A1C1C);
  static const textSecondary = Color(0xFF3E4949);
  static const textMuted = Color(0xFF64748B);

  // Border / Divider
  static const border = Color(0xFFBDC9C8);
  static const borderLight = Color(0xFFF1F5F9);

  // Feedback
  static const error = Color(0xFFE53935);

  // Gradients — 必须对齐 Figma 起止色与方向
  static const primaryActionGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF008080), Color(0xFF006565)],
  );
}
```

### 2.3 颜色规则

- 从 Figma **逐层**取色，写入 Token 后再引用
- 页面背景可能是 `#F9F9F9` 等浅灰，**禁止**默认 `Scaffold` 纯白
- 渐变必须核对 Figma **角度**（不要一律 `topLeft → bottomRight`）
- 透明度用 `withValues(alpha: 0.3)`，色值仍来自 Token

### 2.4 禁止

```dart
// ❌
color: Color(0xFF00897B)
color: Colors.white
backgroundColor: Theme.of(context).colorScheme.primary

// ✅
color: AppColors.primary
backgroundColor: AppColors.pageBackground
```

---

## 3. app_spacing.dart

### 3.1 Scale

```dart
abstract final class AppSpacing {
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;

  /// 多数页面 ListView / Column 左右边距（以 Figma 为准，常见 16）
  static const pageHorizontal = 16.0;

  /// 合规/权限类页面若 Figma 为 15，单独常量，不与 pageHorizontal 混用
  static const pageHorizontalCompact = 15.0;
}
```

### 3.2 使用

```dart
// ❌
padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)

// ✅
padding: EdgeInsets.symmetric(
  horizontal: figmaSp(context, AppSpacing.pageHorizontal),
  vertical: figmaSp(context, AppSpacing.sm),
)
```

### 3.3 模块布局常量

当同一模块多页复用一组间距时，建 `*_layout.dart`：

```dart
abstract final class WalletLayout {
  WalletLayout._();
  static const sectionGap = 16.0;
  static const cardHorizontal = 12.0;
}
```

---

## 4. app_typography.dart

### 4.1 原则

- 所有 `TextStyle` 通过工厂方法生成，传入 `BuildContext` 以应用 `figmaSp`
- 禁止在 Widget 内 inline 完整 `TextStyle`（除一次性 prototype，提交前必须抽走）

### 4.2 模板

```dart
import 'package:flutter/material.dart';
import '../layout/figma_scale.dart';
import 'app_colors.dart';

abstract final class AppTypography {
  /// 页面大标题，如 28/w700
  static TextStyle displayTitle(BuildContext context) => TextStyle(
        fontSize: figmaSp(context, 28),
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.2,
      );

  /// 区块标题，如 16/w700
  static TextStyle sectionTitle(BuildContext context) => TextStyle(
        fontSize: figmaSp(context, 16),
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );

  /// 卡片标题，如 14/w600
  static TextStyle cardTitle(BuildContext context) => TextStyle(
        fontSize: figmaSp(context, 14),
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  /// 正文，如 14/w400
  static TextStyle body(BuildContext context) => TextStyle(
        fontSize: figmaSp(context, 14),
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.5,
      );

  /// 辅助说明，如 12/w500
  static TextStyle caption(BuildContext context) => TextStyle(
        fontSize: figmaSp(context, 12),
        fontWeight: FontWeight.w500,
        color: AppColors.textMuted,
      );

  /// 主按钮，如 18/w600
  static TextStyle button(BuildContext context) => TextStyle(
        fontSize: figmaSp(context, 18),
        fontWeight: FontWeight.w600,
      );

  /// 金额大字
  static TextStyle amountHero(BuildContext context) => TextStyle(
        fontSize: figmaSp(context, 32),
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );
}
```

### 4.3 字号对照表（375 基准，按 Figma 调整）

| 用途 | 字号 | 字重 |
|------|------|------|
| 页面大标题 | 28 | w700 |
| 区块标题 | 16 | w700 |
| 卡片标题 | 14 | w600 |
| 正文 | 14–15 | w400 |
| 辅助 | 12 | w500 |
| 按钮 | 18 | w600 |
| Tab / 小标签 | 10–12 | w500 |

**以 Figma 为准**；上表为 Taka Flash 常见默认值。

---

## 5. app_radius.dart

```dart
abstract final class AppRadius {
  static const xs = 8.0;
  static const sm = 10.0;   // 按钮常见
  static const md = 12.0;   // 卡片常见
  static const lg = 16.0;
  static const pill = 999.0;
}
```

```dart
BorderRadius.circular(figmaSp(context, AppRadius.md))
```

---

## 6. app_shadows.dart

Figma `drop-shadow` 应对照写入，禁止随意 `elevation`：

```dart
abstract final class AppShadows {
  static List<BoxShadow> card(BuildContext context) => [
        BoxShadow(
          color: const Color(0x0A000000), // black 4% — 来自 Figma
          blurRadius: figmaSp(context, 10),
          offset: Offset(0, figmaSp(context, 4)),
        ),
      ];
}
```

提取步骤：

1. Figma Inspect → Effects → drop shadow
2. 记录：x, y, blur, spread, color+alpha
3. 写入 `AppShadows`，Widget 只引用

---

## 7. figma_scale.dart

```dart
const double kFigmaDesignWidth = 375;

double figmaScale(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width <= 0) return 1;
  return width / kFigmaDesignWidth;
}

double figmaSp(BuildContext context, double value) =>
    value * figmaScale(context);

/// 1px 边框/分割线：对齐物理像素，避免糊
double figmaSpCrisp(BuildContext context, double value) {
  final dpr = MediaQuery.devicePixelRatioOf(context);
  return (figmaSp(context, value) * dpr).round() / dpr;
}
```

---

## 8. 从 Figma 提取 Token 的步骤

1. 打开页面 Frame → Inspect
2. 背景：Fill 色值 → `AppColors`
3. 文字：Font size / Weight / Line height → `AppTypography`
4. Auto layout gap / padding → `AppSpacing`
5. Corner radius → `AppRadius`
6. Effects → `AppShadows`
7. **不要**把 hex 直接留在 Widget

---

## 9. 常见错误

| 错误 | 正确 |
|------|------|
| `fontSize: 14` | `AppTypography.body(context)` |
| `EdgeInsets.all(16)` | `figmaSp(context, AppSpacing.md)` |
| 每页重复 TextStyle | 抽 Typography 工厂 |
| 颜色按页面散落到 80 个常量 | 先语义色，不够再加模块前缀 |
| 渐变方向猜 | 读 Figma angle |
