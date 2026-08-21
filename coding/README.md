# 编码与修改规则

写代码、改 bug、提 PR 时的行为约束 — **不是 UI 规范**。

| 文件 | 说明 |
|------|------|
| **`minimal-scoped-changes.md`** | 只改用户指定问题 |
| `project-conventions.md` | 钉版本、禁 enum、防抖 |
| `app-strings.md` | 文案进 AppStrings |
| `network.md` | http Client、AES、刷新保留旧数据 |
| `git.md` | 仅用户要求时提交 |
| `security.md` | 禁止提交密钥 |

拷贝清单与脚本见仓库根目录 **`NEW-PROJECT.md`**。不要 `cp coding/*.md` 时漏掉新文件；用 bootstrap 脚本更稳。
