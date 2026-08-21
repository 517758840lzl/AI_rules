# 新项目实践入口

从本仓库拷规则到新 Flutter 借贷 App 时，**只看这一页**。  
不要把整个仓库原样塞进 `.cursor/rules/`。

---

## 0. 先定 4 件事（拷规则之前）

| 项 | 怎么定 | 默认（只上一次架、同类业务） |
|----|--------|------------------------------|
| 状态管理 | GetX / Riverpod | **GetX**（赶工）；团队已熟 Riverpod 可继续 |
| 路由 | 二选一，禁止混用 | GetX 路由 **或** go_router |
| 网络 | http / Dio | **官方 `http` + 自封装 Client** |
| Figma | fileKey + 375 宽 | 填进 `figma-design.md` 再开始画 UI |

架构目录见 `architecture/flutter-modules.md`。

---

## 1. 拷什么 / 不拷什么

### 必须拷到 `.cursor/rules/`（改成 `.mdc`）

```
coding/minimal-scoped-changes.md
coding/project-conventions.md
coding/app-strings.md
coding/network.md
coding/git.md
coding/security.md
architecture/flutter-modules.md
ui/flutter-ui-standards.md
ui/flutter-ui-tokens.md
ui/flutter-ui-components.md
ui/flutter-ui-page-layouts.md
ui/flutter-ui-delivery-checklist.md
ui/figma-ui-fidelity.md
ui/figma-svg-flutter.md
ui/figma-design.md          ← 拷完立刻改成新项目 Figma
platform/android-conventions.md
platform/ios-adaptation-sop.md
```

一键脚本：`tooling/scripts/bootstrap-cursor-rules.sh <新项目根目录>`

### 按需拷

| 文件 | 何时 |
|------|------|
| `platform/api-obfuscation.md` | 后端 **确实** 混淆 path / json key |
| `platform/proguard-rules.pro` | 用 `google_mlkit_face_detection` 打 release |
| `tooling/scripts/*` | 需要真机 scrcpy |

### 禁止拷进 `.cursor/rules/`

| 路径 | 原因 |
|------|------|
| `project-archives/**` | 旧项目密钥、包名、接口；会污染 Agent |
| `NEW-PROJECT.md` / 各目录 README | 给人看的，不是 Agent 规则 |

---

## 2. 拷完立刻改这 3 处

1. **`figma-design.md`**：fileKey、链接、主 node（模板里是占位符）
2. **`android-conventions.md`**：`applicationId` 正式 / 测试
3. **`project-conventions.md`**：App 名；若用 GetX，把注释里的品牌示例改掉

再补新项目自己的：

- `lib/core/theme/`（colors / spacing / typography / radius）
- `docs/APP_FLOW.md`（页面清单 + Figma nodeId）
- `docs/ui/`（每页一份，模板：`ui/docs-templates/ui-page-doc-template.md`）

---

## 3. 建议的 alwaysApply（避免规则过载）

Cursor 里 **alwaysApply: true** 建议只留：

- `minimal-scoped-changes`
- `security`
- `app-strings`
- `project-conventions`
- `flutter-ui-standards`
- `figma-design`（填好新项目链接之后）

其余已是 `alwaysApply: false` + globs。不要把 15 个文件全开 alwaysApply。

---

## 4. 第一周落地顺序

```
Day 1  工程骨架：modules 目录 + http Client + 主题 Token 空壳
Day 1  填 figma-design + APP_FLOW
Day 2  onboarding（splash / 隐私 / 权限 / 落地）
Day 3  登录 OTP
Day 4+ KYC → wallet → borrow → orders → repay
每页：Figma → docs/ui → Token/组件 → Page → Checklist
```

---

## 5. Agent 怎么用这套规则

- **改 bug**：`minimal-scoped-changes` 优先于一切「优化」
- **做 UI**：`flutter-ui-standards` → Token → 组件 → 布局模板 → Checklist
- **接接口**：`network.md`；有混淆再开 `api-obfuscation`
- **提交**：`git.md`；密钥：`security.md`
