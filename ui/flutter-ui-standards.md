---
description: Flutter 借贷 App UI 开发总标准 — 工作流、分层、禁止项、与 Figma 对齐
globs: lib/**/*.dart,assets/**,docs/**
alwaysApply: true
---

# Flutter UI 开发总标准

> 适用于 375 宽 Figma 的借贷 App（KYC + 钱包首页 + 借款 + 订单 + 还款）。
> 配套（拷到 `.cursor/rules/` 后按文件名引用）：
> - `figma-ui-fidelity.md` / `figma-svg-flutter.md` / `figma-design.md`
> - `app-strings.md` / `flutter-ui-tokens.md` / `flutter-ui-components.md`
> - `flutter-ui-page-layouts.md` / `flutter-ui-delivery-checklist.md`

---

## 1. 目标

**快**：Token + 组件库 + 页面模板，页面只做拼装。  
**准**：所有数值来自 Figma → Token，交付前截图对比，禁止 magic number 和凭感觉近似。

---

## 2. 开发顺序（强制）

每个页面必须按此顺序，**禁止跳过直接写 Page**：

```
① 读 Figma（get_design_context + get_screenshot）
② 写 docs/ui/<page>.md（结构、nodeId、间距、踩坑）
③ 缺 Token → 补 core/theme/（colors / spacing / typography / radius）
④ 缺组件 → 补 shared/widgets/ 或 modules/<x>/widgets/
⑤ 写 Page（只拼装，不写复杂业务）
⑥ 真机截图 vs Figma 并排对比
⑦ 过 flutter-ui-delivery-checklist.md
```

---

## 3. 分层职责

| 层级 | 目录 | 职责 | 禁止 |
|------|------|------|------|
| **Token** | `core/theme/` | 颜色、间距、字号、圆角 | 在 Widget 写 `Color(0x...)`、裸数字 |
| **原子组件** | `shared/widgets/` | 按钮、输入框、Header、双按钮栏 | 写业务逻辑、调 API |
| **业务组件** | `modules/*/widgets/` | 钱包卡、产品列表、订单卡片 | 跨模块 import 其他模块 pages |
| **页面** | `modules/*/pages/` | 布局拼装、ref.watch 状态 | 复杂计算、直接 http 请求 |
| **状态** | `controllers/` 或 `providers/` | 业务逻辑、接口、状态机 | 构建 Widget 树 |
| **文案** | `core/l10n/app_strings.dart` | 所有用户可见文字 | Widget 硬编码字符串 |

---

## 4. Figma 约定

### 4.1 设计稿基准

- **画布宽度**：375（与 `kFigmaDesignWidth = 375` 一致）
- **一个 Frame = 一个 Page 状态**（default / loading / empty / error 各一 Frame 更佳）
- **命名**：`模块/页面/状态`，如 `home/wallet/default`
- URL `node-id=6-458` → MCP 参数 `nodeId: "6:458"`

### 4.2 必做 MCP 步骤

1. `get_design_context` — 结构、样式、子节点
2. `get_screenshot` — 交付对比用基准图
3. 记录到 `docs/ui/<page>.md`：nodeId、背景色、间距、字号、资源列表

### 4.3 缩放规则

```dart
// 一般尺寸（padding、字号、宽高）
figmaSp(context, value)

// 1px 边框、分割线（防糊）
figmaSpCrisp(context, value)
```

- 所有 Figma 标注数值 **必须** 经 `figmaSp` 传入，禁止直接 `EdgeInsets.all(16)`。
- 唯一例外：值为 0、或明确写明的「逻辑像素不缩放」常量（需在 page doc 注明）。

---

## 5. Design Token（摘要，详见 flutter-ui-tokens.md）

### 5.1 四类 Token

| 类型 | 文件 | 示例 |
|------|------|------|
| 颜色 | `app_colors.dart` | `AppColors.primary`, `AppColors.textMuted` |
| 间距 | `app_spacing.dart` | `AppSpacing.md` (= 16) |
|  typography | `app_typography.dart` | `AppTypography.title(context)` |
| 圆角 | `app_radius.dart` | `AppRadius.button` (= 10) |

### 5.2 颜色分层

- **语义色**：`primary`, `textPrimary`, `textMuted`, `error`, `pageBackground`
- **组件色**：`homeWalletCardBg` — 仅当语义色无法表达时，按模块前缀命名
- **禁止**：Widget 内 `Color(0xFF00897B)`；`Colors.white` 代替设计稿浅底

### 5.3 间距分层

- **页面级**：`pageHorizontal`（多数 16，部分合规页 15 — 按 Figma 定一种并写进 page doc）
- **区块级**：`xs=8`, `sm=12`, `md=16`, `lg=24`
- **组件级**：写在 `*_layout.dart` 常量类（如 `TakaMarketingHomeLayout.sectionGap`）

---

## 6. 文案（摘要，详见 app-strings.md）

- 全部 `AppStrings.xxx`，按 feature 分组
- Figma 原文入库，不擅自翻译
- 接口字段原样展示，不写自译 fallback
- 接口未返回的文案 **不本地默认填充**（弹窗、好评等）

---

## 7. 资源（摘要）

### 7.1 路径

- 统一登记在 `core/assets/app_image_assets.dart`（或 `*_res.dart`）
- 目录：`assets/images/<feature>/`
- `pubspec.yaml` 按 feature 声明

### 7.2 格式选择

| 类型 | 格式 | 说明 |
|------|------|------|
| 图标 | SVG（清洗后）或 PNG @3x | 见 `figma-svg-flutter.md` |
| 插图/照片 | PNG @3x | `get_screenshot` 导出，`file` 确认 PNG |
| 简单色块 | 代码绘制 | 不导出切图 |

### 7.3 SVG 硬性要求

- 入库前 `grep 'var(--'` 必须无匹配
- `SvgPicture.asset` 必须指定 `width` + `height`（`figmaSp`）
- 禁止 Material Icons 代替设计稿图标（除非设计确认无资源）

---

## 8. 页面结构（摘要，详见 flutter-ui-page-layouts.md）

常见四类：

- **A 标准内页**：Header + Expanded(滚动) + 底按钮
- **B 首页 Tab**：Header + RefreshIndicator + ListView + 可选 FAB
- **C 弹窗**：`Column(mainAxisSize: min)` 自适应，禁止固定死高度 Stack
- **D 表单/KYC**：Header + ScrollView + sticky 底按钮

**全局禁止**：

- 用 Figma **绝对定位 bottom**（如 48px）当 `padding-bottom`；底部用 `safeAreaBottom + figmaSp(8)`
- 最后一张卡片 `margin-bottom` + 下方再 `SizedBox` 相同间距（间距翻倍）
- 设计稿没有的入口（隐私链接、额外按钮）

---

## 9. 组件规则（摘要，详见 flutter-ui-components.md）

- 第 **2** 次出现的相同 UI → 必须抽组件
- 主 CTA、Outlined 按钮 → 用 `GuardedElevatedButton` / `GuardedOutlinedButton`（1s 防抖）
- 页面 Header → `TakaMainHeader` / `TakaSubpageHeader`，不重复写 AppBar
- 双按钮底栏 → `DualActionBar`

---

## 10. 状态 UI

每个页面 PRD / page doc 必须列清：

| 状态 | 要求 |
|------|------|
| loading | 首次无数据：全屏或骨架；有缓存：保留旧 UI + RefreshIndicator |
| empty | 专用空态组件，不空白页 |
| error | Toast / SnackBar / 内联错误（与 PRD 一致） |
| normal | 对照 Figma default Frame |

---

## 11. 多语言 / 长文案

- 孟加拉语等通常比英语更长：必须测 **overflow**（`maxLines` + `overflow: TextOverflow.ellipsis` 或允许换行）
- 禁止固定宽度 Text 不加弹性
- 按钮内长文案允许 `FittedBox` 或减小 horizontal padding（需在 page doc 记录）

---

## 12. 禁止清单（汇总）

```
❌ Widget 内 Color(0x...) 或 Colors.xxx 代替设计色
❌ Widget 内裸数字 padding/margin/fontSize（不经 figmaSp + Token）
❌ Widget 内硬编码用户可见文案
❌ 跳过 Figma 直接搭 UI
❌ Material Icons 代替设计图标
❌ SVG 未清洗 var(--fill-0) 就入库
❌ 添加设计稿没有的 UI 元素
❌ 接口空数据时自造默认文案
❌ 弹窗固定高度 Stack 导致内容被裁切
❌ 同一间距 margin + SizedBox 叠加
```

---

## 13. 每页文档（必须）

复制本仓库 `ui/docs-templates/ui-page-doc-template.md` → 新项目 `docs/ui/<page>.md`，至少包含：

- Figma nodeId + 链接
- 页面结构 ASCII 图
- 顶/中/底区间距表
- 子组件规格
- 资源表
- 常见错误（踩坑）
- 交付 Checklist

权限页完整示例：本仓库 `ui/docs-templates/permission-declaration-page.md`

---

## 14. 推荐 core/theme 文件结构（新项目）

```
lib/core/theme/
├── app_colors.dart
├── app_spacing.dart
├── app_typography.dart
├── app_radius.dart
└── app_shadows.dart      # 可选，对齐 Figma drop-shadow
lib/core/layout/
└── figma_scale.dart      # figmaSp / figmaSpCrisp
lib/core/assets/
└── app_image_assets.dart
lib/core/l10n/
└── app_strings.dart
lib/shared/widgets/
├── app_button.dart
├── app_text_field.dart
├── dual_action_bar.dart
├── main_header.dart
├── subpage_header.dart
├── guarded_buttons.dart
└── center_toast.dart
```

---

## 15. 与工作流集成

### 15.1 新项目复制到 Cursor

```bash
mkdir -p .cursor/rules
# 完整拷贝清单见仓库 NEW-PROJECT.md 或 tooling/scripts/bootstrap-cursor-rules.sh
cp /Users/flynn/Desktop/rules/ui/*.md .cursor/rules/
cd .cursor/rules && for f in *.md; do mv "$f" "${f%.md}.mdc"; done
```

### 15.2 改项目专属项

- `figma-design.md`：换成 **本项目** Figma fileKey / 链接（不要用归档里的旧稿）
- `app_colors.dart`：从新项目 Figma 提取色板
- `docs/APP_FLOW.md`：页面清单 + nodeId 索引

---

## 16. 参考实现（Taka Flash 仓库路径，不是本规则库）

下面路径在 **`bd_-taka-flash`** 里，新项目按同样职责自建文件，不要假设这些路径已存在。

| 能力 | 路径 |
|------|------|
| Figma 缩放 | `lib/core/layout/figma_scale.dart` |
| 颜色 | `lib/core/theme/app_colors.dart` |
| 资源 | `lib/core/assets/taka_image_assets.dart` |
| 双按钮 | `lib/shared/widgets/login_shared_widgets.dart` |
| 权限页范例 | `docs/permission-declaration-page.md` |
| 模块布局常量 | `lib/features/home/widgets/taka_marketing_home_layout.dart` |
