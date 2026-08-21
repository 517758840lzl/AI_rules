# 编码与修改规则

写代码、改 bug、提 PR 时的行为约束 — **不是 UI 规范**。

| 文件 | 说明 |
|------|------|
| **`minimal-scoped-changes.md`** | 只改用户指定问题，禁止顺手重构 |
| `project-conventions.md` | Dart/Flutter 工程约定（禁 enum、依赖钉版本、防抖等） |
| `app-strings.md` | 文案进 AppStrings，禁止硬编码与自译 |

## 复制到新项目

```bash
mkdir -p .cursor/rules
cp /Users/flynn/Desktop/rules/coding/*.md .cursor/rules/
cd .cursor/rules && for f in *.md; do mv "$f" "${f%.md}.mdc"; done
```
