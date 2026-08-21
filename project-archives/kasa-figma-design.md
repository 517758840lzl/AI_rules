---
description: Kasa Loan Figma 索引 — 仅归档，禁止拷进新项目 .cursor/rules
alwaysApply: false
---

# Figma 设计稿 — Kasa Loan（归档）

> **不要**复制到新项目 Cursor 规则。新项目用 `ui/figma-design.md` 模板填写自己的 fileKey。

- **文件**: Kasa-Loan-加纳-福袋3
- **fileKey**: `7FnctKnECfso9u5TFATwti`
- **链接**: https://www.figma.com/design/7FnctKnECfso9u5TFATwti/Kasa-Loan-%E5%8A%A0%E7%BA%B3-%E7%A6%8F%E7%94%B03
- **主画布 nodeId**: `2:410`（设计稿）

URL 中 `node-id=2-410` → MCP 参数 `nodeId: "2:410"`。

## 流程文档

完整页面清单与 Active Loan 对照见 **`docs/APP_FLOW.md`**（实现 UI 前先读该文件，少重复扫 Figma）。

## MCP 工作流

1. Figma MCP — `get_design_context` / `get_screenshot` / `get_metadata`
2. 资源导出 PNG @3x 到 `assets/images/<feature>/`；若用 SVG 见 **`.cursor/rules/figma-svg-flutter.mdc`**（必须清洗 `var(--fill-0, …)`）
3. 文案写入 `lib/core/l10n/app_strings.dart`
