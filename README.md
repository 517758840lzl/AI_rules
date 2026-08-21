# 借贷 Flutter 项目可复用套件

从 **Taka Flash**（`bd_-taka-flash`）与既有 **Kasa** 约定整理，给下一个项目快速落地用。

目标目录：`/Users/flynn/Desktop/rules`

---

## 目录结构

| 路径 | 用途 |
|------|------|
| `*.md`（根目录） | Cursor Agent 规则 / 工程约定（带 YAML frontmatter，可当 `.mdc` 用） |
| `scripts/` | Android 真机镜像 + `flutter run`（scrcpy，项目无关） |
| `vscode/` | VS Code / Cursor Tasks 模板 |
| `docs-templates/` | 可参考的页面实现说明模板（按项目改品牌/Figma node） |
| `flutter-ui-*.md` | **Flutter UI 标准套件**（总标准 / Token / 组件 / 布局 / 交付清单） |
| `kasa-*.md` | **Kasa 专用**参考（总结 / 发包流程），新项目按需对照，勿原样当业务规则 |
| `taka-flash-project-summary.md` | **Taka Flash 专用**阶段总结（身份/加密/KYC/首页/采集），新项目勿原样当业务规则 |

---

## 下一个项目怎么用

### 1. Cursor 规则

```bash
# 在新仓库根目录
mkdir -p .cursor/rules
# 复制通用规则（建议改扩展名为 .mdc；也可保持 .md）
cp /Users/flynn/Desktop/rules/{android-conventions,api-obfuscation,app-strings,figma-design,figma-svg-flutter,figma-ui-fidelity,flutter-ui-standards,flutter-ui-tokens,flutter-ui-components,flutter-ui-page-layouts,flutter-ui-delivery-checklist,ios-adaptation-sop,minimal-scoped-changes,project-conventions}.md \
  .cursor/rules/
# 可选：统一改成 .mdc
cd .cursor/rules && for f in *.md; do mv "$f" "${f%.md}.mdc"; done
```

复制后**按新项目改一版**：

- `project-conventions.md` / `android-conventions.md`：去掉 Kasa 包名、按钮类名等品牌绑定
- `figma-design.md`：换成新项目 Figma 链接 / node
- `api-obfuscation.md`：若新项目无 path 混淆，可删或不启用

**建议始终带上（跨项目通用）：**

- `minimal-scoped-changes.md`
- `app-strings.md`
- `figma-ui-fidelity.md`
- `figma-svg-flutter.md`
- **`flutter-ui-standards.md`**（UI 总标准，入口文档）
- **`flutter-ui-tokens.md`**
- **`flutter-ui-components.md`**
- **`flutter-ui-page-layouts.md`**
- **`flutter-ui-delivery-checklist.md`**

### 2. Android 真机镜像脚本

```bash
mkdir -p scripts .vscode
cp /Users/flynn/Desktop/rules/scripts/*.sh scripts/
chmod +x scripts/*.sh

# Tasks：若已有 tasks.json，把里面的 tasks 数组合并进去；否则整文件拷贝并改名
cp /Users/flynn/Desktop/rules/vscode/tasks.android-mirror.json .vscode/tasks.json
```

脚本假定仓库布局为：

```
<project>/
  scripts/
    android_pick_device.sh
    android_mirror.sh
    install_scrcpy_macos.sh
    run_android_with_mirror.sh
```

| 命令 | 作用 |
|------|------|
| `./scripts/install_scrcpy_macos.sh` | 无 Homebrew 安装 scrcpy |
| `./scripts/android_mirror.sh` | 只镜像真机 |
| `./scripts/run_android_with_mirror.sh` | 镜像 + `flutter run`（优先真机） |

### 3. 文档模板

- `docs-templates/permission-declaration-page.md`：权限声明页「顶固定 / 中滚动 / 底吸」布局约定，复制到新项目 `docs/` 后改 Figma node 与资源名。
- `docs-templates/ui-page-doc-template.md`：**每个页面**的 UI 实现文档模板，复制到 `docs/ui/<page>.md` 后按 Figma 填写。

### 4. UI 标准套件（详细）

| 文件 | 说明 |
|------|------|
| `flutter-ui-standards.md` | **总入口**：工作流、分层、禁止项、与 Figma 对齐 |
| `flutter-ui-tokens.md` | Design Token：颜色 / 间距 / 字号 / 圆角 / 阴影 |
| `flutter-ui-components.md` | 组件库：三层划分、必用组件、抽取规则 |
| `flutter-ui-page-layouts.md` | 六类页面布局模板（内页 / Tab / 弹窗 / 表单 / 三段式 / 相机） |
| `flutter-ui-delivery-checklist.md` | 交付前自检清单（PR 必过） |

与既有规则关系：`figma-ui-fidelity.md` 管 Figma 还原；`figma-svg-flutter.md` 管 SVG；`app-strings.md` 管文案；UI 套件管 **怎么快且准地落地**。

---

## 根目录规则一览

| 文件 | 说明 | 新项目 |
|------|------|--------|
| `minimal-scoped-changes.md` | 只改用户指定问题 | 直接用 |
| `app-strings.md` | 文案进 AppStrings，禁止自译 | 直接用 |
| `figma-ui-fidelity.md` | UI 对照 Figma | 直接用 |
| `figma-svg-flutter.md` | SVG 清洗再入库 | 直接用 |
| `flutter-ui-standards.md` | UI 开发总标准（入口） | 直接用 |
| `flutter-ui-tokens.md` | Design Token 规范 | 直接用 |
| `flutter-ui-components.md` | 组件库规范 | 直接用 |
| `flutter-ui-page-layouts.md` | 页面布局模板 | 直接用 |
| `flutter-ui-delivery-checklist.md` | UI 交付自检 | 直接用 |
| `figma-design.md` | Figma 索引 | 改链接 |
| `project-conventions.md` | Dart/Flutter 约定（禁 enum、依赖钉版本等） | 改品牌名 |
| `android-conventions.md` | minSdk/targetSdk、applicationId | 改 applicationId |
| `ios-adaptation-sop.md` | Flutter 项目 iOS 适配步骤 SOP | 直接用 |
| `api-obfuscation.md` | 混淆 path / 字段匹配 | 按架构取舍 |
| `kasa-project-summary.md` | Kasa 接口级总结 | 仅参考 |
| `taka-flash-project-summary.md` | Taka Flash 阶段完结总结（配置/加密/KYC/首页/采集） | 仅参考，勿当新项目业务规则 |
| `kasa-release-workflow.md` | Kasa 发包流程 | 可改编成新项目发包清单 |

---

## 来源

- Scripts / VS Code tasks / 权限页模板：`bd_-taka-flash`
- 多数 Cursor 约定：Kasa 工程实践沉淀（已在本目录）
- `ios-adaptation-sop.md`：Easy Moni iOS 适配实践（`easy_moni_new`）
