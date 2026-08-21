---
description: UI 实现必须对照 Figma 核对样式、颜色、背景
globs: lib/**/*.dart
alwaysApply: true
---

# Figma UI 还原标准

实现 **每一个 UI 页面/组件** 前必须先读 Figma，实现后对照截图自检。**样式、颜色、背景** 是最高优先级，不得凭感觉近似。

## 必做流程（每个页面）

1. **Figma MCP** — `get_design_context` + `get_screenshot`（fileKey `7FnctKnECfso9u5TFATwti`，nodeId 见 `docs/APP_FLOW.md`）
2. **提取 token** — 逐层记录：
   - 页面/卡片 **背景色**（含 `#FCF8FF` 等浅底，勿默认 `Colors.white` / `Scaffold` 白）
   - **渐变**（起止色 + **角度**，如 `137.37deg` `#6200EE` → `#6B4EFF`）
   - **阴影**（offset、blur、spread、颜色 alpha）
   - **圆角、间距、字号、字重、行高、字色**
3. **写入** `lib/core/theme/app_colors.dart` / `app_text_styles.dart`，UI 只引用 token，**禁止魔法数色值**散落在 widget 里
4. **资源** — 图标/插图用 Figma `get_screenshot` 导出 **PNG @3x** 到 `assets/images/<feature>/`，`file` 确认是 PNG；**禁止** Material Icons 代替设计稿图标（除非设计稿明确无资源且用户同意）
5. **布局** — 375 基准用 `figmaSp()`；padding/margin 对齐 Figma 标注
6. **交付前** — 与设计截图并排对比：背景、渐变方向、卡片阴影、按钮态、禁用态

## 常见错误（禁止）

- 用系统默认主题色代替 Figma 色值
- Header 渐变只用 `topLeft → bottomRight` 而不核对 Figma **角度**
- 卡片阴影用 `elevation` 或随意 `BoxShadow`，未对齐 Figma `drop-shadow`
- 页面背景与设计不一致（如设计 `#FCF8FF`，代码用纯白）
- 跳过 Figma 直接「搭大概结构」

## 参考

- 流程与 nodeId： `docs/APP_FLOW.md`
- Figma 链接与 MCP： `.cursor/rules/figma-design.mdc`
