# Kasa Loan 发包完整流程

发版目标：**修问题、上功能，但不改变已验证业务行为**。流程分七阶段，按顺序执行；任一阶段未通过则停止发包。

关联文档：`kasa-project-summary.md`；通用工程约定见 `coding/project-conventions.md`。

---

## 阶段 0 — 发版原则（全程有效）

- **最小 diff**：只改与本次需求直接相关的代码；不顺手重构、不顺手「优化」相邻模块。
- **不改契约**：接口 path、header 混淆、提交 body 字段名、AES 规则与线上保持一致。
- **业务判断用 `code`，提交用 `apiKey`**（见同目录 `api-obfuscation` 规则）。
- **禁止** release 包携带 Mock 分支、调试入口、假 referrer/假 AF 数据。
- 注释 / commit / 规则中 **禁止出现外部参考项目产品名**。

---

## 阶段 1 — 发版范围与代码审查

### 1.1 确认变更范围

```bash
git status
git diff main...HEAD          # 或当前发版基线分支
git log main..HEAD --oneline
```

- [ ] 每个改动文件能对应到需求或 bug，无无关文件
- [ ] 无 `.env`、keystore、密钥文件误提交
- [ ] `pubspec.yaml` 依赖版本仍为 **固定版本**（禁止 `^`）

### 1.2 发版期禁止项

- [ ] 未改登录 / 订单状态机 / 加密 / 公共参数合并逻辑（除非需求明确）
- [ ] 未改 `AppConstants` 订单 Tab 的 `appShowStatusList` 映射
- [ ] 未用明文 `apiKey` 新增 UI 分支

---

## 阶段 2 — 环境与配置（Release 必查）

### 2.1 `lib/core/config/app_config.dart`

| 项 | Release 要求 |
|----|----------------|
| `productionBaseUrl` | 上线域名，无 `todo` |
| `apiPackageName` | **`com.app.kasaloan`**（与 Play 包名一致） |
| `apiAppId` | **`1GACQOPB`**（公共参数 `appId`，非 pkg_name） |
| `aesKey` / `encryptionHeaderKey` / `encryptionHeaderValue` | **上线渠道**密钥，非测试 key |
| `headerKeyMap` | 与渠道混淆表一致（token 等） |
| `analyticsDevKey` | 已填；空则 AppsFlyer 不初始化 |
| `appsFlyerId` | 兜底 AFID（拉不到 UID 时用） |
| `privacyPolicyUrl` | 可访问 |
| `smsFilterKeywords` | 与现网词表一致；改词表需联调上传 SMS |

### 2.2 版本号

- [ ] `pubspec.yaml`：`version: x.y.z+build` 已递增 **build 号**（Android `versionCode`）
- [ ] 发版说明 / CHANGELOG 已更新（若团队要求）

### 2.3 Android 包名与签名

- [ ] Release **`applicationId = com.app.kasaloan`**（`android/app/build.gradle.kts`）
- [ ] 测试包若启用 `applicationIdSuffix = ".test"`，**不得**用测试包上架
- [ ] Release **必须使用正式 keystore**（当前模板若仍为 debug 签名，上架前必须替换）
- [ ] `minSdk 24`，`targetSdk` / `compileSdk` **≥ 36**

### 2.4 iOS（若本期发 iOS）

- [ ] Bundle ID、签名证书、Provisioning Profile 与 App Store 一致
- [ ] `Info.plist` 权限描述文案完整

---

## 阶段 3 — 构建与静态检查

```bash
flutter pub get
dart analyze
flutter test                    # 若有测试
cd android && ./gradlew :app:assembleRelease && cd ..
# 或
flutter build apk --release
# Play 上架
flutter build appbundle --release
```

- [ ] `dart analyze` 无 **error**
- [ ] Release 构建 **成功**，无新增 Gradle / Pod 报错
- [ ] 安装 Release 包（或 internal track）到真机，冷启动无 crash

### 资源与 SVG

```bash
grep -r 'var(--' assets/images/**/svg/*.svg || echo "SVG OK"
```

- [ ] 无 `var(--fill` 未清洗 SVG
- [ ] 新增 PNG 已 `file` 确认为 PNG；路径已在 `pubspec.yaml` 与对应 `*_res.dart`

---

## 阶段 4 — 归因与公共参数

### 4.1 Install Referrer（`referrer`）

**来源**：Google Play Install Referrer API（Play 安装 UTM 字符串）。

**链路**（三处须一致）：

```
MainActivity  getInstallReferrer
  → QuantyraSignalHub.readStoreAttributionToken()
PlatformService.getInstallReferrer()
  → syncBaseArgsAttribution（main bootstrap）
  → fetchReferrerToBaseArgs（Splash 并行）
  → BaseArgs.referrer → toMap() / smsLogin
```

- [ ] MethodChannel 名 **Dart / 原生均为 `getInstallReferrer`**
- [ ] 缓存 key：**SharedPreferences `'referrer'`**
- [ ] **Play 渠道安装包**验证：登录或公共参数可看到 UTM（侧载为空属正常）
- [ ] 勿在 release 伪造 referrer

### 4.2 AppsFlyer

- [ ] `AnalyticsTracker.init()` 正常；`appsFlyerId` 有缓存或实时 UID
- [ ] 关键事件（如 `appActivated`）无 crash

### 4.3 公共请求参数

- [ ] `BaseArgs.toMap()`：`appId`、`app_version`、`appsFlyerId`、登录态 `user_id` / `loginStaticKey` 正确
- [ ] POST JSON body 加密为 `{"data":"<base64>"}`；GET / multipart **不加密**

---

## 阶段 5 — 全链路功能回归（真机）

按 **用户路径** 测，不只测改动点。建议清数据冷启动 + 保留登录态各测一遍。

### 5.1 冷启动与 onboarding

| 步骤 | 检查点 |
|------|--------|
| Splash | 正常跳转；并行拉 referrer 不阻塞路由 |
| 权限申明页 | 文案来自 `AppStrings`；Hero 可滚动；无 overflow |
| 登录 | 发码 / 验证码登录成功；`referrer` 随登录 body |
| 登录后路由 | `PostLoginService` → KYC 或 Home 正确 |

### 5.2 KYC / 进件

- [ ] Step1～3、Survey 表单展示与提交
- [ ] 图片字段用 **`code`** 区分正反面 / OCR；提交用接口 **`apiKey`**
- [ ] OCR 回填、校验与混淆环境一致

### 5.3 首页 Hero **大卡片**（紫色区）

**注意**：大卡片在 `home_hero_resolver.dart`；**白色小状态卡片**在 `home_status_card_presentation.dart`，分开回归。

| 用户态 | Hero 金额标签 | Hero 按钮 / 点击 |
|--------|---------------|------------------|
| 审核中 | **Loan Amount** | Under Review（新客） |
| 放款中 | **Loan Amount** | Disbursing → 提现 Tab |
| 放款失败 | **Loan Amount** | Disbursement Failed → 提现 Tab |
| 额度生成中 | **Available Amount**（勿误改为 Loan Amount） | 可点 → Review Tab |
| 待提现 | Available Amount | Withdraw All |
| 还款 / 逾期 | 对应还款标签 | Repay → 还款 Tab |
| 申请额度 | Maximum Loan Amount | Apply for Limit |

- [ ] 下方产品列表、Tab（Home / Loans / Me）切换正常
- [ ] 「全部申请」卡片仅在 **rejectApply 到期 / 提现额度失效** 出现

### 5.4 借款 / 订单

- [ ] 确认借款页：期限 + 利率标签英文 **不溢出**（`Wrap` 布局）
- [ ] 确认 / 取消 / 倒计时 / 优惠券
- [ ] 订单列表三 Tab：还款 `[4,6]`、审批 `[1,2,3,7,101,102]`、提现 `[99,5,8]`
- [ ] 订单详情、还款、展期（若有）

### 5.5 设备数据采集（Android + 已授权）

`AppConfig.fetchDataCodes`：`device`、`applist`、`sms`、`location`

- [ ] 登录后 / 回前台 `DeviceSyncService` 上传无 crash
- [ ] SMS 关键词过滤与现网一致
- [ ] 原生采集类（`com/quantyra/kasaloan/QuantyraSignalHub`）MethodChannel 正常

### 5.6 其他页面

- [ ] 客服、优惠券、Me（隐私 / 登出）
- [ ] 401 / 会话失效跳转登录
- [ ] 主 CTA 防抖（TapGuard）无重复提交

---

## 阶段 6 — UI / 文案终检

- [ ] 新改 UI 对照 Figma 截图（背景色、渐变角度、阴影、圆角）
- [ ] 用户可见文案 **仅在 `AppStrings`**；接口字段原样展示不翻译
- [ ] 375 宽度下无明显 overflow（尤其英文）

---

## 阶段 7 — 提交、发包、上架后

### 7.1 提交前

- [ ] commit message 描述 **why**，不含外部项目名
- [ ] 仅 stage  intentional 文件；`com/quantyra/` Java 与 MainActivity 同步提交
- [ ] CI（若有）通过

### 7.2 上架

- [ ] 上传 **AAB/APK** 到正确 track（internal → production）
- [ ] Store  listing 包名与 `com.app.kasaloan` 一致
- [ ] 隐私政策 URL 与 App 内一致

### 7.3 上架后 24h 内

- [ ] 生产环境登录、首页、进件、下单 smoke test
- [ ] 后台归因 / 安装数据 referrer 有上报（Play 安装用户）
- [ ] 监控 crash、API 5xx、加密失败日志

---

## 附录 — 联调/回归用原始接口 Path

> 下列为 **原始 path**（文档、后台联调用）。代码内 `api_endpoints.dart` 为混淆 path（`/kl/...`），以注释为准对照。

| 功能 | 原始 Path | 方法 |
|------|-----------|------|
| 发 OTP | `/register/app/sendSms` | POST |
| 登录 | `/login/v2/smsLogin` | POST |
| 退出 | `/login/loginOut` | POST |
| 用户基础信息 | `/user/queryUserBase` | POST |
| 用户状态 | `/user/v2/userStatus` | POST |
| 字典 | `/user/dict` | POST |
| 地区 | `/query/queryRegion` | POST |
| KYC 批量提交 | `/user/userInfoBatch` | POST |
| 图片上传 | `/user/userMediaSingle` | multipart |
| 绑卡 | `/user/userCard` | POST |
| 首页聚合 | `/loan/application/home/aggregate` | POST |
| 订单统计 | `/v3/loan/application/statistics` | POST |
| 订单列表 | `/v3/loan/application/list` | POST |
| 订单详情 | `/v3/loan/application/detail` | POST |
| 确认借款 | `/loan/saas/confirmV2` | POST |
| 提交借款 | `/loan/application/submit` | POST |
| 提现 | `/loan/saas/once/withdrawalV3` | POST |
| 还款 Token | `/repay/genTempRepayToken` | POST |
| 功能开关 | `/app/switchConfig` | POST |
| 上传状态 | `/fetch/query/upload-status` | POST |
| SMS 上传 | `/fetch/user/message` | POST gzip |
| App 列表上传 | `/fetch/user/appList` | POST gzip |
| 定位上传 | `/fetch/user/position` | POST |
| 设备上传 | `/fetch/user/device` | POST |
| 埋点 | `/label/event/submit` | POST |

---

## 快速命令备忘

```bash
# 静态检查
dart analyze

# Android Release
flutter build appbundle --release

# SVG 清洗检查
grep -r 'var(--' assets/images/**/svg/*.svg || echo "OK"

#  diff 发版范围
git diff main...HEAD --stat
```

---

## 常见问题

| 现象 | 说明 |
|------|------|
| referrer 为空 | Debug 侧载 / 非 Play 安装，正常；用 Play internal 包验证 |
| Hero 标签不对 | 确认改的是 **大卡片** `home_hero_resolver`，不是小卡片 |
| 额度生成中标签变了 | 该态应保持 **Available Amount**，不是 Loan Amount |
| 接口字段匹配失败 | 检查是否误用明文 `apiKey` 做分支 |
| Release 无法安装 | 检查签名配置是否仍为 debug |
