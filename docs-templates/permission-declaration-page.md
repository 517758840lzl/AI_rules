# 权限声明页 — 实现参照

> Figma node `6:458`（权限声明）  
> 代码：`lib/features/permission/permission_declaration_page.dart`

## 页面结构（三段式）

```
┌─────────────────────────────┐
│  固定顶区：插图 + 标题 + 副标题   │  不滚动
├─────────────────────────────┤
│  中间 ListView：权限说明内容      │  可滚动
├─────────────────────────────┤
│  固定底栏：Decline / Accept     │  不滚动
└─────────────────────────────┘
```

**不要**把底部信任框和按钮一起固定；**不要**把整个页面（含顶区）塞进同一个滚动区。中间说明滚动、双按钮吸底是已定方案。

## 顶区（固定）

| 元素 | 规格 |
|------|------|
| 页面背景 | `#FFFFFF`（`AppColors.white`） |
| 状态栏 | `TakaSystemUiScope(backgroundColor: white)`，与页面同色 |
| 顶区起点 | `statusBarTop + figmaSp(13)` |
| 插图 | `permissionHero`，176 × 180，`BoxFit.contain` |
| 插图 → 标题 | 13 |
| 标题区左右 | 27 |
| 标题 | 28 / w700 / `#1A1B22`，居中 |
| 标题 → 副标题 | 8 |
| 副标题 | 15 / `#464555` / lineHeight 1.5，居中 |
| 副标题 → 列表 | 14 |

## 中间滚动区（ListView）

- 水平 padding：**15**
- 列表底部 padding：**16**（仅给滚动内容留白，不含按钮区高度）
- 区块之间统一间距：**16**
- **不要**在最后一个 PermissionCard 后再叠一层 16 + card margin（会变成 32，红框过大）

### 内容顺序（必须与 Figma 一致）

1. 顶部信任框 `_TrustBox`（`permissionsTrustTop`）
2. 分区标题 **Permissions You Authorize**
3. Location → SMS → Camera（`_PermissionCard` ×3）
4. 分区标题 **Data Collected Automatically**
5. Device Info → App List（`_PermissionCard` ×2，最后一张 `isLast: true`）
6. 底部信任框 `_TrustBox`（`permissionsTrustBottom`，`centered: true`）

## 底部按钮栏（固定）

- 容器：`ColoredBox(white)` + `Padding`
- 左右：**15**（与列表对齐）
- 顶距（与滚动区分隔）：**16**
- 底距：**`bottomInset + figmaSp(8)`**（仅安全区 + 8px，不要用 Figma 稿里的 48px）
- 组件：`DualActionBar(horizontalPadding: 0)`（外层已 pad 15，避免重复）
- 按钮高度：50；圆角：12；间距：8

## 子组件规格

### `_TrustBox`（灰色信任说明）

- 背景 `#F3F3F4`，圆角 12，边框 `#BDC9C8` @ 30% alpha
- padding：13 × 17
- 图标：`permissionTrustBadge`，30 × 30
- 文案：12 / w500 / letterSpacing 0.24 / `textSecondary`
- 顶部框：`CrossAxisAlignment.start`
- 底部框：`centered: true`

### `_PermissionCard`（白色权限卡片）

- 白底，圆角 12，阴影 `black 5% / blur 10 / offset-y 4`
- padding：13 × 17
- 左侧色条：7 × 24，`primaryDark`，圆角 8
- 标题：14 / w600；描述：14 / `textSecondary`
- 卡片间距：除最后一张外 `margin-bottom: 16`

### `_SectionTitle`

- 16 / w700 / `#0B1C30`
- `padding-bottom: 12`

## 交互与路由

| 操作 | 行为 |
|------|------|
| Accept | 请求系统权限 → `markPermissionAccepted` → `go(landing)` |
| Decline | `clearPermissionAccepted` → `push(privacy)` |
| Accept 加载中 | `DualActionBar.acceptLoading`，禁止重复点击 |

启动流程：**Splash → 权限声明 → 落地页**（不在启动时强跳隐私页）。

## 文案来源

全部走 `AppStrings`（`lib/core/l10n/app_strings.dart`），禁止页面内硬编码或自行翻译。秘鲁合规文案以 PRD / 设计稿为准（如 trust 文案中的 Peru 数据保护法）。

## 资源

| 资源 | 路径 |
|------|------|
| 顶图 | `assets/images/permission/hero_security.png` |
| 信任徽章 | `assets/images/permission/ic_trust_badge.svg` |

## 复用检查清单

- [ ] 已读 Figma `6:458` 截图，内容顺序与间距对齐
- [ ] 顶区固定、中间 `ListView`、底栏固定三分结构
- [ ] 状态栏颜色与白色页面背景一致
- [ ] 列表 horizontal 15，按钮栏 horizontal 15
- [ ] 按钮底距 = `safeAreaBottom + 8`，非 48
- [ ] 最后一张 PermissionCard 无多余 bottom margin
- [ ] 未添加设计稿没有的入口（如隐私链接）
- [ ] 文案全部来自 `AppStrings`

## 常见错误（已踩坑）

1. **区块顺序反了**：「Data Collected」放在「Permissions You Authorize」前面  
2. **红框间距翻倍**：最后卡片 margin 16 + 下方再 SizedBox 16  
3. **按钮贴边**：忘记列表/底栏 horizontal 15  
4. **按钮离底太远**：误用 Figma 绝对定位的 48px 当 bottom padding  
5. **擅自固定整块底部**：信任框 + 按钮一起吸底（用户仅要求按钮固定）  
6. **擅自加 UI**：权限页加隐私政策链接等设计稿没有的元素  
