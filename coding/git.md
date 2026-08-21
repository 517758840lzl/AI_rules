---
description: Git 提交与推送 — 仅用户要求时提交；禁止 destructive git
alwaysApply: false
---

# Git

## 何时提交

- **只有用户明确要求**「提交 / commit / 建 PR / 推送」时才操作 git
- 不要主动 commit、不要主动 push

## 提交前并行看

```bash
git status
git diff
git log -8 --oneline
```

## 提交

- 只 add 与本次需求相关的文件
- **不要** add：`.env`、keystore、含密钥的配置
- 信息用 HEREDOC，1～2 句写 **为什么**
- 不要 `--no-verify`、不要改 git config
- hook 改了文件：未推送且是本会话提交才考虑 amend，否则新 commit

## 禁止（除非用户在本轮明确要求）

- `push --force`、hard reset、跳过 hook
- 向 `main` / `master` 强推（即使用户要求也先警告）
- `git rebase -i`、`git add -i`

## PR

- 用 `gh`；先看相对 main 的 status / log / diff
- body：Summary + Test plan
