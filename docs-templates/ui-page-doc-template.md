# <页面名称> — UI 实现文档

> **Figma node**：`<nodeId>`（如 `6:458`）  
> **Figma 链接**：`<https://www.figma.com/design/...>`  
> **布局模板**：`<A/B/C/D/E/F>` — 见 `flutter-ui-page-layouts.md`  
> **代码路径**：`lib/modules/<module>/pages/<page>.dart`

---

## 1. 页面结构

```
┌─────────────────────────────┐
│  （ASCII 结构图）              │
└─────────────────────────────┘
```

**说明**（哪些区域固定 / 滚动 / 吸底）：

- 顶区：
- 中间：
- 底栏：

---

## 2. 间距与尺寸表

| 元素 / 区间 | 属性 | Figma 值 | Token / 代码 |
|-------------|------|----------|--------------|
| 页面背景 | fill | `#FFFFFF` | `AppColors.white` |
| 列表 horizontal | padding | 16 | `AppSpacing.pageHorizontal` |
| 区块间距 | gap | 16 | `AppSpacing.md` |
| 底栏 bottom | padding | safe + 8 | `padding.bottom + figmaSp(8)` |
| 主按钮高度 | height | 50 | `figmaSp(50)` |
| 主按钮圆角 | radius | 10 | `AppRadius.sm` |
| 标题 | font | 16/w700 | `AppTypography.sectionTitle` |

---

## 3. 颜色

| 用途 | 色值 | Token |
|------|------|-------|
| 页面背景 | | |
| 卡片背景 | | |
| 主文字 | | |
| 次要文字 | | |
| 主按钮背景 | | |
| 边框 | | |

---

## 4.  typography

| 元素 | 字号 | 字重 | 行高 | Token |
|------|------|------|------|-------|
| 页面标题 | | | | |
| 区块标题 | | | | |
| 正文 | | | | |
| 按钮 | | | | |

---

## 5. 子组件

### 5.1 `<ComponentName>`

- 文件：`lib/.../widgets/xxx.dart`
- 背景 / 圆角 / 阴影：
- padding：
- 内部结构：

### 5.2 `<ComponentName>`

（按需复制小节）

---

## 6. 资源

| 资源 | 类型 | Figma 导出 | 路径 |
|------|------|------------|------|
| 顶图 | PNG @3x | get_screenshot | `assets/images/...` |
| 图标 | SVG 清洗后 | asset URL | `assets/images/.../svg/` |

SVG 清洗：`grep 'var(--' <file>` 必须无输出。

---

## 7. 文案（AppStrings）

| Key | 来源 | 说明 |
|-----|------|------|
| `AppStrings.xxx` | Figma 原文 | |
| `AppStrings.yyy` | 接口字段原样 | 禁止翻译 |

---

## 8. 状态

| 状态 | UI 表现 |
|------|---------|
| loading（首次） | |
| loading（刷新） | 保留旧 UI + RefreshIndicator |
| empty | |
| error | |
| normal | 对照 Figma default Frame |

---

## 9. 交互与路由

| 操作 | 行为 |
|------|------|
| 主按钮 | |
| 返回 | |
| 链接 | |

---

## 10. 常见错误（踩坑）

1. 
2. 
3. 

---

## 11. 交付 Checklist

复制 `flutter-ui-delivery-checklist.md` 逐项勾选：

- [ ] A. 设计对照
- [ ] B. Token 合规
- [ ] C. 文案
- [ ] D. 资源
- [ ] E. 布局结构
- [ ] F. 组件
- [ ] G. 状态
- [ ] H. 交互
- [ ] I. 多语言 / 适配
- [ ] J. 代码质量

---

## 12. 变更记录

| 日期 | 变更 | 作者 |
|------|------|------|
| | 初版 | |
