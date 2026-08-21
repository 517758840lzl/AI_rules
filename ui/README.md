# UI 规则

Figma 还原、Design Token、组件库、页面布局、交付自检。

| 文件 | 说明 |
|------|------|
| **`flutter-ui-standards.md`** | **总入口** — 从这里读 |
| `flutter-ui-tokens.md` | 颜色 / 间距 / 字号 / 圆角 / 阴影 |
| `flutter-ui-components.md` | 组件分层、必用组件、抽取规则 |
| `flutter-ui-page-layouts.md` | 六类页面布局模板 |
| `flutter-ui-delivery-checklist.md` | 交付前自检清单 |
| `figma-ui-fidelity.md` | Figma MCP 对照、还原禁止项 |
| `figma-svg-flutter.md` | SVG 清洗入库 |
| `figma-design.md` | Figma 文件链接 / nodeId 索引（按项目改） |
| `docs-templates/` | 每页 UI 文档模板、权限页范例 |

## 复制到新项目

```bash
mkdir -p .cursor/rules docs/ui
cp /Users/flynn/Desktop/rules/ui/*.md .cursor/rules/
cp /Users/flynn/Desktop/rules/ui/docs-templates/ui-page-doc-template.md docs/ui/
cd .cursor/rules && for f in *.md; do mv "$f" "${f%.md}.mdc"; done
```
