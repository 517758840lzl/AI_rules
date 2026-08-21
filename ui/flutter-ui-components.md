---
description: Flutter UI 组件库规范 — 分层、命名、必用组件、抽取规则
globs: lib/shared/widgets/**,lib/**/widgets/**
alwaysApply: false
---

# 组件库规范

**原则**：页面是拼装层；相同 UI 第 2 次出现必须抽组件。

---

## 1. 三层组件

```
shared/widgets/          原子组件 — 全 App 复用，无业务语义
modules/<x>/widgets/     业务组件 — 模块内复用（钱包卡、产品行）
modules/<x>/pages/       页面 — 只拼装，< 200 行为宜
```

### 1.1 依赖方向

```
pages → modules/widgets → shared/widgets → core/theme
```

- `shared/widgets` **不得** import `modules/*/pages`
- 跨模块复用业务组件：提升到 `shared/widgets` 或 `core/widgets`

---

## 2. 命名

| 类型 | 命名 | 示例 |
|------|------|------|
| 原子组件 | `App*` 或功能名 | `AppButton`, `DualActionBar` |
| 业务组件 | 模块前缀 + 语义 | `WalletCard`, `ProductListSection` |
| 文件 | snake_case | `wallet_card.dart` |
| 私有子组件 | `_` 前缀，同文件 | `_TrustBox` |

---

## 3. 必用原子组件清单

新项目 `shared/widgets/` 至少具备：

| 组件 | 用途 | 要点 |
|------|------|------|
| `GuardedElevatedButton` | 主 CTA | 1s 防抖 + loading 态 |
| `GuardedOutlinedButton` | 次要按钮 | 同上 |
| `GuardedInkWell` / `GuardedTap` | 可点击区域 | 防重复点击 |
| `DualActionBar` | Decline + Accept 底栏 | 高 50，圆角 10，间距 8 |
| `MainHeader` | 首页顶栏 | 客服 + 个人中心 |
| `SubpageHeader` | 内页返回头 | 标题居中/左对齐按 Figma |
| `CenterToast` | 居中提示 | 替代随意 SnackBar 样式 |
| `AppTextField` | 输入框 | 统一边框、字号、错误态 |
| `WebViewPage` | H5 容器 | 隐私协议、还款页 |

**禁止**在每个 Page 重新写 ElevatedButton 样式。

---

## 4. 按钮规范

### 4.1 主按钮

```dart
GuardedElevatedButton(
  onPressed: enabled ? onTap : null,
  style: ElevatedButton.styleFrom(
    minimumSize: Size.fromHeight(figmaSp(context, 50)),
    backgroundColor: AppColors.primaryDeeper,
    foregroundColor: AppColors.white,
    elevation: 4,
    shadowColor: AppColors.primaryDeeper.withValues(alpha: 0.3),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(figmaSp(context, AppRadius.sm)),
    ),
    textStyle: AppTypography.button(context),
  ),
  child: Text(label),
)
```

### 4.2 双按钮底栏

- 使用 `DualActionBar`
- 外层已有 horizontal padding 时，传 `horizontalPadding: 0` 避免双倍
- Accept loading 时：`acceptLoading: true`，Decline 禁用

### 4.3 防抖

- 所有导航、提交、支付、借款按钮 **必须** Guarded 系列
- 默认间隔 **1 秒**；异步进行中加锁至完成

---

## 5. Header 规范

### 5.1 首页 MainHeader

- 左侧：Logo 或留空（按 Figma）
- 右侧：客服 + 个人中心
- 高度、图标尺寸从 Figma → `figmaSp`

### 5.2 内页 SubpageHeader

- 左：返回
- 中：标题 `AppTypography.sectionTitle`
- 背景与页面一致，非默认 AppBar 色

---

## 6. 卡片规范

```dart
Container(
  decoration: BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(figmaSp(context, AppRadius.md)),
    border: Border.all(
      color: AppColors.border.withValues(alpha: 0.3),
      width: figmaSpCrisp(context, 1),
    ),
    boxShadow: AppShadows.card(context),
  ),
  padding: EdgeInsets.all(figmaSp(context, AppSpacing.sm)),
  child: child,
)
```

- 阴影用 `AppShadows`，不用 Material `elevation` 近似
- 选中态边框色单独 Token（如 `homeProductSelected`）

---

## 7. 列表 / 产品行

-  Section 标题 + 列表分开组件：`ProductListSection`
-  分割线：`figmaSpCrisp(context, 1)` + 半透明黑
-  最后一项 **不要** 多余 bottom margin（见 page-layouts）

---

## 8. 弹窗 / Dialog

### 8.1 结构

```dart
// ✅ 自适应
Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    // hero / title / content / buttons
  ],
)

// ❌ 固定高度 Stack + SingleChildScrollView 包 маленький内容
SizedBox(height: 400, child: Stack(...))
```

### 8.2 规则

- 内容高度随文案变化（孟加拉语更长）
- 按钮区与内容区分离，必要时内容区 `Flexible` + 滚动
- 全屏弹窗用 `Dialog` + `insetPadding`，不对小屏写死宽高

---

## 9. 图片 / SVG

```dart
SvgPicture.asset(
  AppImageAssets.commonHeadset,
  width: figmaSp(context, 24),
  height: figmaSp(context, 24),
  fit: BoxFit.contain,
)
```

- **必须** width + height
- 路径走 `AppImageAssets`
- SVG 清洗见 `figma-svg-flutter.md`

---

## 10. 抽取时机

| 场景 | 动作 |
|------|------|
| 第 2 次相同布局 | 抽 `shared/widgets` |
| 同一模块 2+ 页相似块 | 抽 `modules/*/widgets` |
| 单页私有、仅 1 次 | 可 `_PrivateWidget` 同文件 |
| 超 80 行 build 方法 | 拆子组件 |

---

## 11. 组件 API 设计

```dart
class WalletCard extends StatelessWidget {
  const WalletCard({
    super.key,
    required this.amountText,
    required this.showBorrowButton,
    this.onBorrow,
  });

  final String amountText;
  final bool showBorrowButton;
  final VoidCallback? onBorrow;

  // 只接收展示数据 + 回调，不接收 Provider / Ref
}
```

- 业务组件 **不传** `WidgetRef`
- 状态由 Page `ref.watch` 后传入
- 便于预览和 golden test

---

## 12. 禁止

- Page 内 100+ 行 `build` 不拆分
- 每个页面 copy 一份按钮 Style
- 业务组件 import 并调用 API
- 弹窗固定高度导致小屏/长文案裁切
- SVG 不设尺寸导致 overflow
