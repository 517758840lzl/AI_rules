---
description: Flutter UI 交付自检清单 — 每个页面提交前必过
globs: lib/**/*.dart,docs/ui/**
alwaysApply: false
---

# UI 交付自检清单

每个页面 / 弹窗 / 组件在 PR 或提交前 **必须** 逐项勾选。  
复制到 `docs/ui/<page>.md` 底部，或 PR 描述中粘贴。

---

## A. 设计对照

- [ ] 已读 Figma `get_design_context` + `get_screenshot`
- [ ] `docs/ui/<page>.md` 已写（nodeId、结构、间距表）
- [ ] 真机或模拟器截图与 Figma **并排对比**过
- [ ] 页面背景色与 Figma 一致（非默认白/灰）
- [ ] 渐变方向、起止色与 Figma 一致
- [ ] 卡片阴影参数与 Figma drop-shadow 一致
- [ ] 未添加设计稿 **没有** 的 UI 元素（链接、按钮、文案块）

---

## B. Token 合规

- [ ] 无 Widget 内 `Color(0x...)` / `Colors.xxx`（除 Token 文件内）
- [ ] 无裸数字 `padding` / `margin` / `fontSize` / `width` / `height`（不经 `figmaSp` + Token）
- [ ] 颜色来自 `AppColors`
- [ ] 间距来自 `AppSpacing` 或模块 `*_layout.dart`
- [ ] 文字来自 `AppTypography` 工厂
- [ ] 圆角来自 `AppRadius`
- [ ] 1px 边框使用 `figmaSpCrisp`

---

## C. 文案

- [ ] 所有用户可见文字来自 `AppStrings`
- [ ] 与 Figma 原文一致，未擅自翻译
- [ ] 接口字段原样展示，无自译 fallback
- [ ] 接口空数据时不填充本地默认文案

---

## D. 资源

- [ ] 图片路径在 `AppImageAssets` 登记
- [ ] `pubspec.yaml` 已声明 asset 目录
- [ ] SVG 已清洗：`grep 'var(--' assets/**` 无匹配
- [ ] `SvgPicture.asset` 已设 width + height（figmaSp）
- [ ] 未用 Material Icons 代替设计稿图标
- [ ] PNG 已确认 `file` 类型为 PNG 非误存

---

## E. 布局结构

- [ ] 使用了正确的页面模板（A/B/C/D/E/F，见 `flutter-ui-page-layouts.md`）
- [ ] 底栏按钮 bottom = `safeAreaBottom + figmaSp(8)`
- [ ] 列表 horizontal 与底栏 horizontal 对齐
- [ ] 最后列表项无双倍 bottom 间距
- [ ] 需要吸底的只有按钮栏，不是整块内容
- [ ] 弹窗 `Column(mainAxisSize: min)`，无固定死高度裁切

---

## F. 组件

- [ ] 主/次按钮使用 Guarded 系列（防抖）
- [ ] 双按钮底栏使用 `DualActionBar`（如适用）
- [ ] Header 使用统一 MainHeader / SubpageHeader
- [ ] 重复 UI 已抽组件，未在 Page 复制粘贴

---

## G. 状态

- [ ] loading 态已实现（首次 / 刷新区分）
- [ ] empty 态已实现
- [ ] error 态与 PRD 一致
- [ ] 刷新中保留旧数据，不闪 0 或空白（首页/列表）

---

## H. 交互

- [ ] 主 CTA 重复点击已防抖
- [ ] 异步 loading 时按钮禁用或显示 indicator
- [ ] 返回/back 与设计一致
- [ ] 键盘弹出时输入框不被遮挡（表单页）

---

## I. 多语言 / 适配

- [ ] 长文案（孟加拉语等）无 overflow 黄黑条
- [ ] 小屏（窄于 375 逻辑宽）布局不破
- [ ] 安全区顶部/底部已处理

---

## J. 代码质量

- [ ] Page `build` 方法 < 150 行（过长已拆 widget）
- [ ] 业务逻辑不在 Widget，在 Controller/Provider
- [ ] 无 debug 色块 / print 残留
- [ ] `flutter analyze` 无新增 error

---

## 快速否决项（任一命中 = 不可合并）

1. 未对照 Figma 截图  
2. Widget 硬编码用户文案  
3. SVG 含 `var(--` 未清洗  
4. 设计稿外擅自加 UI  
5. 底部间距用 Figma 绝对 48px  
6. 弹窗固定高度导致内容显示不全  

---

## PR 描述模板

```markdown
## UI

- 页面：<name>
- Figma node：<id>
- 布局模板：<A/B/C/D/E/F>
- docs/ui/<page>.md：已更新

### 截图对比
- [ ] iOS 真机
- [ ] Android 真机

### Checklist
见 docs/ui/<page>.md 底部勾选
```
