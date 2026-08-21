# AI_rules — 借贷 Flutter 可复用规则库

GitHub: https://github.com/517758840lzl/AI_rules  
本地（SourceTree）：`/Users/flynn/Desktop/rules`

从 **Taka Flash**、**Kasa** 等工程沉淀，按 **功能分类**，方便 Cursor / SourceTree 管理。

---

## 目录结构（按功能）

```
rules/
├── README.md                 ← 你在这里
│
├── ui/                       ← UI 设计与 Figma 还原
│   ├── flutter-ui-standards.md      ★ UI 总入口
│   ├── flutter-ui-tokens.md
│   ├── flutter-ui-components.md
│   ├── flutter-ui-page-layouts.md
│   ├── flutter-ui-delivery-checklist.md
│   ├── figma-ui-fidelity.md
│   ├── figma-svg-flutter.md
│   ├── figma-design.md
│   └── docs-templates/
│
├── coding/                   ← 编码与修改行为（改 bug、PR 范围）
│   ├── minimal-scoped-changes.md    ★ 修改范围
│   ├── project-conventions.md
│   └── app-strings.md
│
├── platform/                 ← Android / iOS / 网络混淆
│   ├── android-conventions.md
│   ├── ios-adaptation-sop.md
│   ├── api-obfuscation.md
│   └── proguard-rules.pro
│
├── tooling/                  ← 脚本与 IDE 任务（非 Agent 规则）
│   ├── android-device-mirror.md
│   ├── scripts/
│   └── vscode/
│
└── project-archives/         ← 历史项目总结（参考用，非通用规则）
    ├── taka-flash-project-summary.md
    ├── kasa-project-summary.md
    └── kasa-release-workflow.md
```

---

## 各分类干什么

| 目录 | 什么时候看 | 典型场景 |
|------|------------|----------|
| **`ui/`** | 做页面、对照 Figma、抽组件 | 新首页、弹窗、KYC 表单 |
| **`coding/`** | 写/改 Dart 代码、控 PR 范围 | Agent 改 bug、禁止顺手重构 |
| **`platform/`** | 配 Android/iOS、接混淆 API | 改 applicationId、上 iOS |
| **`tooling/`** | 真机调试、镜像 | scrcpy、Cursor Tasks |
| **`project-archives/`** | 查旧项目接口/流程 | 勿当新项目强制规则 |

---

## 新项目：复制到 Cursor

### 方式 A — 按类复制（推荐）

```bash
cd <新项目根目录>
mkdir -p .cursor/rules docs/ui

# UI 规则
cp ~/Desktop/rules/ui/*.md .cursor/rules/

# 编码 / 修改规则
cp ~/Desktop/rules/coding/*.md .cursor/rules/

# 平台规则（按需）
cp ~/Desktop/rules/platform/android-conventions.md \
   ~/Desktop/rules/platform/ios-adaptation-sop.md \
   .cursor/rules/
# api-obfuscation.md 无混淆架构可不拷

# 统一 .mdc（可选）
cd .cursor/rules && for f in *.md; do mv "$f" "${f%.md}.mdc"; done

# UI 页面文档模板
cp ~/Desktop/rules/ui/docs-templates/ui-page-doc-template.md docs/ui/
```

### 方式 B — 一键复制常用集

```bash
mkdir -p .cursor/rules
cp ~/Desktop/rules/ui/flutter-ui-*.md \
   ~/Desktop/rules/ui/figma-*.md \
   ~/Desktop/rules/coding/minimal-scoped-changes.md \
   ~/Desktop/rules/coding/app-strings.md \
   ~/Desktop/rules/coding/project-conventions.md \
  .cursor/rules/
```

复制后**必改**：

- `ui/figma-design.md` → 新项目 Figma fileKey / 链接
- `coding/project-conventions.md` → 品牌名、包名
- `platform/android-conventions.md` → applicationId

---

## 工具脚本

```bash
mkdir -p scripts .vscode
cp ~/Desktop/rules/tooling/scripts/*.sh scripts/
chmod +x scripts/*.sh
cp ~/Desktop/rules/tooling/vscode/tasks.android-mirror.json .vscode/tasks.json
```

| 命令 | 作用 |
|------|------|
| `./scripts/install_scrcpy_macos.sh` | 安装 scrcpy |
| `./scripts/android_mirror.sh` | 真机镜像 |
| `./scripts/run_android_with_mirror.sh` | 镜像 + flutter run |

---

## SourceTree 使用

1. 打开本地库：`/Users/flynn/Desktop/rules`
2. Remote：`origin` → `517758840lzl/AI_rules`
3. 改规则 → 提交 → Push
4. 其他机器：`git clone git@github.com:517758840lzl/AI_rules.git`

---

## 规则依赖关系

```
ui/flutter-ui-standards.md（UI 总入口）
  ├── ui/figma-ui-fidelity.md
  ├── ui/figma-svg-flutter.md
  ├── ui/flutter-ui-tokens.md
  ├── ui/flutter-ui-components.md
  ├── ui/flutter-ui-page-layouts.md
  ├── ui/flutter-ui-delivery-checklist.md
  └── coding/app-strings.md（文案）

coding/minimal-scoped-changes.md（改代码时与 UI 规则并列生效）
coding/project-conventions.md
```

---

## 来源

- UI / 权限页模板 / 脚本：`bd_-taka-flash`
- 编码约定：Kasa 工程实践
- iOS SOP：`easy_moni_new`
