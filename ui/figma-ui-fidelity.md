---
description: UI 必须对照 Figma — 颜色、背景、阴影、渐变；禁止凭感觉近似
globs: lib/**/*.dart
alwaysApply: false
---

# Figma UI 还原

实现每个页面/组件前必须读 Figma，实现后对照截图自检。  
**fileKey / nodeId 以 `figma-design.md` 和 `docs/APP_FLOW.md` 为准**，不要用其他项目的稿。

Token 写入 `app_colors.dart` / `app_typography.dart` 等，细则见 `flutter-ui-tokens.md`、`flutter-ui-standards.md`。

## 每个页面必做

1. Figma MCP：`get_design_context` + `get_screenshot`
2. 提取：背景色、渐变（起止色 + **角度**）、阴影（offset/blur/spread/alpha）、圆角、间距、字号字重行高
3. 写入 Token，UI **只引用 Token**，禁止 widget 内魔法数色值
4. 图标：PNG @3x 或清洗后的 SVG；禁止用 Material Icons 代替设计图标（除非设计确认无资源）
5. 布局：375 基准 `figmaSp()`
6. 交付：与设计截图并排对比（含按钮态、禁用态）

## 禁止

- 系统默认主题色代替 Figma 色
- 渐变一律 `topLeft → bottomRight` 而不对角度
- 用 `elevation` 随意代替 Figma drop-shadow
- 浅底稿做成纯白 Scaffold
- 跳过 Figma 直接「搭大概结构」
