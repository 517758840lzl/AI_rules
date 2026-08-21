---
description: 禁止把密钥、token、证书提交进仓库；归档文档含历史密钥勿拷进新项目
alwaysApply: true
---

# 安全

## 禁止提交

- `.env`、keystore、`*.jks`、`google-services.json`（若含生产密钥）
- AES key / IV、partnerKey、AppsFlyer Dev Key 写进 **会公开的规则仓库或 README**
- 真机 token、用户手机号、抓包原文

配置放 `lib/core/config/` 时：新项目用占位符 + 本地未跟踪文件，或 CI 注入。  
**本 AI_rules 的 `project-archives/` 含历史项目真实配置，不要复制到新项目 rules，也不要贴进 Issue。**

## Agent

- 不要在回复里完整复述密钥
- 用户要求 commit 时：先检查 diff 有无密钥文件

## 加密实现

- 算法与后端一致（常见 AES-CBC + 约定 IV）
- 用现有 `encrypt` / 项目 CryptoUtils，不要另起一套「兼容」实现
