---
description: 本项目 Figma 文件索引 — 拷到新项目后必须改成真实 fileKey
alwaysApply: true
---

# Figma 设计稿（本项目）

> 拷到新项目后 **立刻替换** 下面占位符。填错会导致 Agent 画错稿。

- **文件名**: `<PRODUCT> Figma`
- **fileKey**: `<REPLACE_FILE_KEY>`
- **链接**: `https://www.figma.com/design/<REPLACE_FILE_KEY>/...`
- **设计宽度**: **375**
- **主画布 nodeId**: `<REPLACE>`（URL 里 `node-id=2-410` → MCP `nodeId: "2:410"`）

## 流程文档

页面清单与 nodeId 写在新项目 **`docs/APP_FLOW.md`**。实现 UI 前先读，少重复扫 Figma。

## MCP 工作流

1. `get_design_context` / `get_screenshot` / `get_metadata`
2. PNG @3x → `assets/images/<feature>/`；SVG 见 `figma-svg-flutter.md`（必须清洗 `var(--fill-0, …)`）
3. 文案写入 `lib/core/l10n/app_strings.dart`

## 旧项目 Figma（不要当本项目用）

Kasa 稿索引在仓库 `project-archives/kasa-figma-design.md`，**不要**拷进新项目 `.cursor/rules/`。
