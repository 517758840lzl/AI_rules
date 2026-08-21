---
description: Centralize copy in AppStrings; never self-translate or invent text
globs: lib/**/*.dart
alwaysApply: true
---

# App copy / strings

All user-facing text must live in `lib/core/l10n/app_strings.dart` (`AppStrings`).

- Do not hardcode UI strings in widgets, pages, or providers.
- Add new copy to `AppStrings` first, then reference `AppStrings.xxx` in UI code.
- Group strings by feature (permission, login, home, coupon, etc.).
- Use helper methods for formatted strings (e.g. `AppStrings.phoneCounter(current, max)`).

## Source of truth（不要擅自做主）

| 类型 | 规则 |
|------|------|
| **Figma 设计稿** | 文案与设计稿一致，原样写入 `AppStrings`；设计是英文就用英文，是中文就用中文。 |
| **接口 / mock 字段** | `instructions`、`templateName` 等 **原样展示**，禁止翻译成中文或英文 fallback。 |
| **产品 / 接口说明** | 系统提示、空态、错误文案以设计稿或接口文档为准，勿自造措辞。 |
| **无来源的文案** | 不要编造；缺设计/接口/产品说明时先问，不要猜。 |

## 禁止

- 把接口英文字段「翻译」成中文占位（如 `Discount coupons` → `减免借款费用`）。
- 为 API 字段写自译 fallback（`xxxFallback` 掩盖空数据）。
- 未经 Figma 标注自行改 UI 语言或措辞。
