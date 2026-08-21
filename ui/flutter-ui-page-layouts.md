---
description: Flutter 页面布局模板 — 四类标准结构、间距、底部安全区、滚动约定
globs: lib/**/pages/**,lib/features/**/*_page.dart
alwaysApply: false
---

# 页面布局模板

375 基准；间距经 `figmaSp`；底部距 = **`safeAreaBottom + figmaSp(8)`**，不用 Figma 绝对定位 bottom。

---

## 模板 A：标准内页（Subpage）

**适用**：订单详情、还款详情、银行卡、客服、优惠券、借款确认（非 Tab）

```
┌─────────────────────────────┐
│  SubpageHeader（固定）        │
├─────────────────────────────┤
│                             │
│  Expanded                   │
│    ListView / CustomScroll  │  ← 可滚动内容
│                             │
├─────────────────────────────┤
│  底部主按钮（可选，固定）      │  safeBottom + 8
└─────────────────────────────┘
```

```dart
Scaffold(
  backgroundColor: AppColors.pageBackground,
  body: Column(
    children: [
      SubpageHeader(title: AppStrings.xxx, onBack: () => context.pop()),
      Expanded(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: figmaSp(context, AppSpacing.pageHorizontal),
          ),
          children: [...],
        ),
      ),
      if (showBottomCta)
        Padding(
          padding: EdgeInsets.fromLTRB(
            figmaSp(context, AppSpacing.pageHorizontal),
            figmaSp(context, AppSpacing.md),
            figmaSp(context, AppSpacing.pageHorizontal),
            MediaQuery.paddingOf(context).bottom + figmaSp(context, 8),
          ),
          child: PrimaryButton(...),
        ),
    ],
  ),
)
```

---

## 模板 B：首页 / Tab 主页

**适用**：Home Tab、审核员营销首页

```
┌─────────────────────────────┐
│  MainHeader（固定）           │
├─────────────────────────────┤
│  RefreshIndicator           │
│    ListView                 │
│      钱包卡                  │
│      产品列表                │
│      营销区块                │
│                             │
│                    [FAB]    │  ← 可选，Stack 右下
└─────────────────────────────┘
│  BottomNavigationBar        │
└─────────────────────────────┘
```

### 规则

- 首次无数据：`isLoading && data == null` → 全屏 loading
- 刷新有缓存：**保留旧 UI**，仅 `RefreshIndicator` 转圈
- FAB 用 `Stack` + `Positioned`，勿挡 BottomNav 点击区
- ListView 底部 padding 为 FAB / BottomNav 留空

```dart
if (homeState.isLoading && homeData == null)
  const Center(child: CircularProgressIndicator())
else
  RefreshIndicator(
    onRefresh: () => ref.read(homeProvider.notifier).refresh(force: true),
    child: ListView(...),
  )
```

---

## 模板 C：弹窗 / Dialog

**适用**：借款结果、结清祝贺、优惠券、五星好评、Retention

```
┌─────────────────────────────┐
│  [X] 可选关闭                 │
│  Hero 图（按 Figma 比例）      │
│  标题                         │
│  说明（可换行）                │
│  [主按钮]                     │
│  [次按钮] 可选                 │
└─────────────────────────────┘
     ↑ Column mainAxisSize: min
```

### 规则

- **禁止**固定 `height: 400` 的 Stack 包全部内容
- 长文案孟加拉语：标题/正文允许 multiline
- 图片宽度：`figmaSp(context, designWidth)`，高度 `BoxFit.contain`
- 接口无文案时不渲染对应 Text（不填本地默认）

---

## 模板 D：表单 / KYC 多步页

**适用**：KYC 申请、Survey、证件拍照说明

```
┌─────────────────────────────┐
│  KycScaffold Header          │
├─────────────────────────────┤
│  Expanded                    │
│    SingleChildScrollView     │
│      表单项...               │
│      bottom padding for bar  │
├─────────────────────────────┤
│  StickyBottomBar（固定）      │
└─────────────────────────────┘
```

### 规则

- 键盘弹出：`resizeToAvoidBottomInset: true`
- 输入框获焦：必要时 scroll to visible（`taka_kyc_scroll_focus` 类工具）
- 提交按钮 sticky，不随键盘消失（按 Figma；若设计在键盘上方则 follow 设计）

---

## 模板 E：三段式（权限声明类）

**适用**：权限声明、部分 onboarding

**完整规格见** 本仓库 `ui/docs-templates/permission-declaration-page.md`

```
┌─────────────────────────────┐
│  固定顶区（插图+标题）         │  不滚动
├─────────────────────────────┤
│  ListView 中间内容            │  滚动
├─────────────────────────────┤
│  固定底栏（双按钮）            │  不滚动
└─────────────────────────────┘
```

### 关键间距（权限页已验证）

| 位置 | 值 |
|------|-----|
| 列表 horizontal | 15 |
| 底栏 horizontal | 15（与列表对齐） |
| 底栏 bottom | `safeAreaBottom + figmaSp(8)` |
| 区块间距 | 16 |
| 按钮高 | 50 |
| 按钮圆角 | 10~12 |

### 禁止

- 顶区 + 中间 + 底栏 **整体** 一个 ScrollView
- 信任框 + 按钮 **一起** 吸底（仅按钮吸底）
- 最后一张卡片 `margin-bottom: 16` 后再 `SizedBox(height: 16)`

---

## 模板 F：全屏相机 / 人脸

**适用**：证件拍摄、Face Liveness

- 预览层：`CameraPreview` 全屏
- UI  overlay：SVG 框、提示，按 Figma 定位
- 按钮区：底部 safe area，不与预览控件重叠

---

## 通用间距规则

### 页面 horizontal

- 默认 `AppSpacing.pageHorizontal`（16）
- 合规页若 Figma 为 15 → `pageHorizontalCompact`，**整页统一**，不混用

### 区块垂直间距

- 同级区块：`AppSpacing.md`（16）
- 标题到内容：`12` 或 Figma 标注
- 卡片列表项之间：最后一张 **不加** 双倍 margin

### 底部按钮

```dart
final bottom = MediaQuery.paddingOf(context).bottom + figmaSp(context, 8);
```

**禁止**使用 Figma 画布上距底 48px 的绝对值作为 padding（那是整屏坐标，不是 safe area 逻辑）。

---

## Scaffold 背景

```dart
Scaffold(
  backgroundColor: AppColors.pageBackground, // 或 Figma 指定的 white
  ...
)
```

- 白底页：`AppColors.white` + 状态栏同色（`SystemUiScope`）
- 灰底页：对齐 Figma，不用默认 Scaffold 白

---

## SafeArea 使用

| 场景 | 做法 |
|------|------|
| 全屏自定义 Header | 手动 `MediaQuery.paddingOf(context).top` |
| 标准 Scaffold body | 按 Figma 决定是否包 SafeArea |
| 底栏按钮 | 必须处理 `padding.bottom` |

---

## 滚动 physics

- 可下拉刷新：`AlwaysScrollableScrollPhysics()`
- Nested 滚动：优先扁平化，避免 NestedScrollView 除非必要
- 空列表也要能触发 RefreshIndicator

---

## 状态栏 / 导航栏

```dart
// 白底页示例
AnnotatedRegion<SystemUiOverlayStyle>(
  value: SystemUiOverlayStyle.dark.copyWith(
    statusBarColor: AppColors.white,
  ),
  child: ...,
)
```

与页面背景一致，禁止 status bar 色与 header 脱节。

---

## 页面文档要求

每个使用模板的页面，在 `docs/ui/<page>.md` 首行标明：

```markdown
布局模板：E（三段式）
Figma node：6:458
```

---

## 常见错误汇总

1. 底部 padding 用 Figma 绝对 48px  
2. 最后元素 margin + SizedBox 间距翻倍  
3. 刷新时清空 UI 闪 0（应保留缓存）  
4. 弹窗固定高度裁切  
5. 设计稿没有的链接/按钮  
6. 整页一个 ScrollView 导致底栏随滚动消失（应吸底）
