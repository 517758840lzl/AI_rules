# AI_rules — 借贷 Flutter 可复用规则库

GitHub: https://github.com/517758840lzl/AI_rules  
本地：`/Users/flynn/Desktop/rules`

**实践从这里开始：[`NEW-PROJECT.md`](./NEW-PROJECT.md)**  
（拷什么、不拷什么、拷完改哪三处、第一周顺序。）

---

## 目录（按功能）

```
rules/
├── NEW-PROJECT.md            ★ 新项目实践入口
├── README.md
│
├── architecture/             模块划分、GetX/Riverpod、依赖方向
├── ui/                       Figma、Token、组件、布局、Checklist
├── coding/                   改动范围、约定、网络、Git、安全、文案
├── platform/                 Android / iOS / 混淆（按需）
├── tooling/                  scrcpy 脚本 + bootstrap-cursor-rules.sh
└── project-archives/         旧项目总结 — 禁止拷进 Cursor
```

| 目录 | 何时用 |
|------|--------|
| `architecture/` | 新建工程、划文件夹 |
| `ui/` | 做页面、对 Figma |
| `coding/` | 写/改 Dart、接接口、提交 |
| `platform/` | 包名、iOS、混淆、ProGuard |
| `tooling/` | 真机镜像、一键拷规则 |
| `project-archives/` | 查旧项目（勿当本项目规则） |

---

## 一键拷到新项目

```bash
chmod +x ~/Desktop/rules/tooling/scripts/bootstrap-cursor-rules.sh
~/Desktop/rules/tooling/scripts/bootstrap-cursor-rules.sh /path/to/new-app
```

然后改：

1. `.cursor/rules/figma-design.mdc` — 本项目 Figma
2. `.cursor/rules/android-conventions.mdc` — applicationId
3. 不要拷 `project-archives/`

---

## SourceTree

本地库 `/Users/flynn/Desktop/rules` → remote `517758840lzl/AI_rules` → 改完 commit + push。

---

## 规则怎么叠

```
NEW-PROJECT.md                 人读
minimal-scoped-changes         改任何代码时
flutter-ui-standards           做 UI
network + flutter-modules      接接口 / 建模块
security                       始终
api-obfuscation                仅混淆后端
```

拷进 Cursor 后文件名扁平（无 ui/ 前缀），互相引用用 **文件名**。

---

## 来源

Taka Flash UI/脚本、Kasa 约定、Easy Moni iOS SOP。归档里的品牌/密钥 **不适用于** 新包。
