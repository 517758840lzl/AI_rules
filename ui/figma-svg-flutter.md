---
description: Figma 导出 SVG 与 flutter_svg 兼容性 — 入库前必须清洗
globs: assets/**/*.svg,lib/**/*.dart
alwaysApply: false
---

# Figma SVG → flutter_svg

Figma MCP / `get_design_context` 返回的 asset URL 常为 **SVG**，但 **flutter_svg 不支持 Figma 默认写法**，直接 `SvgPicture.asset` 会导致 **图标不显示（空白）**。此问题已多次出现，导出后 **必须清洗再入库**。

## 不兼容项（必须处理）

| Figma 导出 | flutter_svg | 处理 |
|-----------|-------------|------|
| `fill="var(--fill-0, #4800B2)"` | 不支持 CSS `var()` | 改为 `fill="#4800B2"` |
| `stroke="var(--stroke-0, #000)"` | 同上 | 改为 `stroke="#000000"` |
| 空 `<g opacity="0">` 占位 | 无影响，可删 | 可选清理 |

## 入库前必做

1. **下载** — `curl -sL "<figma asset url>" -o assets/images/<feature>/svg/icon_xxx.svg`
2. **校验类型** — `file icon_xxx.svg` 必须是 `SVG`，不是 PNG 误存为 `.svg`
3. **清洗 fill/stroke** — 全文替换 `var(--fill-0, #HEX)` → `#HEX`（保留括号内色值）
4. **自检** — `grep 'var(--' assets/images/**/svg/*.svg` 应 **无匹配**
5. **对照** — 与同目录已可用的 SVG（如 `assets/images/home/svg/icon_support.svg`）对比，确认 fill 为 `#RRGGBB` 字面量

```bash
# 批量检查（有输出 = 未清洗，不能提交）
grep -r 'var(--' assets/images/**/svg/*.svg || echo "OK"
```

## Flutter 侧

- 使用 `SvgPicture.asset(path, width: figmaSp(...), height: figmaSp(...), fit: BoxFit.contain)`
- **不要**对带固有色的 Figma 图标加 `ColorFilter`（除非设计稿要求单色 tint）
- 资源路径登记在对应 `*_res.dart`，并在 `pubspec.yaml` 声明目录

## 何时用 PNG 代替 SVG

- 清洗后仍无法渲染（复杂滤镜、mask、foreignObject 等）
- 用 Figma MCP **`get_screenshot`** 导出 **@3x PNG**（见 `figma-design.mdc`），`file` 确认是 PNG

## 禁止

- 从 Figma curl 下来直接存盘、不 grep 就接 `SvgPicture.asset`
- 把 SVG 内容存成 `.png` 或把 PNG URL 存成 `.svg`
- 图标空白时只调尺寸/Filter，不先查 SVG 里是否有 `var(--`
