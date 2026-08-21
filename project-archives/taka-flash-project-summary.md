# Taka Flash 项目总结（阶段完结）

> 仓库：`bd_-taka-flash` · 孟加拉现金贷 · 默认 UI **孟加拉语**  
> 截止：`master` `db6963c`（AES encrypted，2026-08-17），工作区干净、已与远端同步。  
> 参考实现可看 `active-loan`，但本包接口 path、请求头、渠道、AES key/IV **都是自己的，不能抄 Active 的 key**。  
> 工程约定见 `coding/minimal-scoped-changes.md`、`coding/app-strings.md`、`platform/android-conventions.md` 等。  
> **本文档是本包专用总结，新项目勿原样当业务规则。**

---

# 零、身份与配置（换包 / 改代码先看这里）

配置收拢在 `lib/core/config/taka_app_constants.dart`。`app_config.dart` 已删。`ApiConfig` 构造函数不再藏业务默认值（尤其不能再默认 `acqChannel='Active'`）。

| 配置项 | 当前值 | 说明 |
|--------|--------|------|
| 应用名 | Taka Flash | |
| 商店 / `applicationId` | `com.lawkwa.takaflash` | **商店身份，不要改** |
| `TakaAppConstants.packageName` / MethodChannel | `com.lawkwa.takaflash` | **不要跟 namespace 走** |
| Android `namespace` | `com.app.takaflash` | 源码包名，和商店 ID 不是一回事 |
| Kotlin 源码包 | `com.application.takaflash` | MainActivity / CapturePipeline |
| Java `PlatformBridge` | `com.app.takaflash.platform` | import 已对齐 |
| API Base | `https://www.lawkwatechideas.com/server/` | 注释里另有测试域 `https://api.zzyd.click/` |
| 渠道 `acqChannel` | `TakaFlash` | |
| `acqChannelIndex` | `0` | |
| `partnerKey` | `2fb854eb3e00ccf362de4e5c4e71f3f5` | |
| AES Key | `-lMZJ8fxeR1Tq5CYicOm4p10wLpEsPEk` | 独立 key |
| AES IV | `0381951e930ce334` | **独立 IV**，不是 key 前 16 位 |
| 加密方式 | AES-CBC | POST JSON body 为纯 base64 |
| AppsFlyer Dev Key / defaultAfid | `TvjK7RCEfTqdjkXRpnzY7P` | **不要禁用 AppsFlyer** |
| 隐私政策 | `https://www.lawkwatechideas.com/security/data-protection/index.html` | |
| `devAlwaysRequireLogin` | `false` | 调试开关，未要求不要删 |
| 默认展示额度 | `50,000` | 可被接口缓存覆盖 |

## 请求头映射（`ApiConfig.defaultHeaderKeyMap`）

| 原名 | 实际 Header |
|------|-------------|
| `acqChannel` | `Source-Route` |
| `acqChannelIndex` | `Source-Position` |
| `token` | `Source-Session` |
| `partnerKey` | `Source-Partner-Key` |
| `disableEncBody` | `X-Disable-Enc-Body`（**已注释，请求不再带**） |

`appVersion` / `clientType` / `deviceId` / `advId` 无映射时用原名。

## 硬约束（后续改动不要碰）

- 不要当 BN/ZH 上线 i18n；语言切换已删。
- 不要改 SMS / 定位权限产品策略。
- 不要删 scrcpy / `taka_dev_preview` / `devAlwaysRequireLogin`（除非明确要求）。
- 不要改 `applicationId`。
- 不要把 `TakaAppConstants.packageName` 改成跟 `namespace` / Kotlin package 走。
- 最小改动，不扩删首页/订单/KYC schema 里无关的 `新 ?? 旧` 字段映射。
- 不要用 `@SuppressLint("HardwareIds")`。

---

# 一、路由

| Path | 页面 |
|------|------|
| `/splash` | Splash |
| `/` | 隐私政策（首次） |
| `/permission` | 权限声明 |
| `/landing` | 落地页 |
| `/login` | 登录 |
| `/kyc/apply` | KYC 资料（个人信息 / 身份） |
| `/kyc/face` | 人脸活体 |
| `/kyc/survey` | 问卷调查（第 4 步） |
| `/kyc/matching` | 匹配中（首贷 KYC 完成后） |
| `/home` | 首页（含 Tab） |
| `/loan/products` | 产品列表 |
| `/loan/confirm` | 借款确认 |
| `/loan/bank` | 绑卡 / 收款账户 |
| `/order/detail` | 订单详情 |
| `/repayment/detail` | 还款 / 展期 |
| `/loans/repaid-history` | 已还历史 |
| `/account/bank-cards` | 银行卡 |
| `/account/coupons` | 优惠券 |
| `/account/customer-service` | 客服 |
| `/privacy/view` | 隐私政策查看 |

主流程：登录 → KYC（含活体）→ 首页选品 → 借款确认 → 放款/订单 → 还款/展期。

---

# 二、网络与加密

文件：`api_client.dart`、`api_config.dart`、`crypto_utils.dart`、`taka_api_routes.dart`。

## 2.1 加密规则（已打开，对齐 active-loan 流程，用本包 key/IV）

- `encryptRequestBody` / `decryptResponseBody`：`aesKey.isNotEmpty` 即为开。
- **会加密**：POST JSON 请求体 → AES-CBC → HTTP body 直接是 base64（**不是** `{encryptionMethod, data}`）。
- **会解密**：对应回包。
- **仍明文**：GET、form（如启动配置）、multipart 上传、活体视频。
- 明文回包 path：`/storage/attachments/upload`、`/kyc/liveness/video-proof`。
- `X-Disable-Enc-Body: true` **已注释**。带这个头服务端会跳过加密。
- 热重载不够，要重新跑接口才能验加密。

## 2.2 主要接口 path

登录 / 会话：

- `POST /core/security/sms-code`
- `POST /core/account/access`
- `/core/member/profile`
- `/core/account/closure`、`/core/session/revoke`

KYC：

- `/kyc/workflow/progress`
- `/kyc/workflow/form-elements`
- `/kyc/application/materials`
- `/kyc/application/draft`
- `/kyc/identity/ocr-check`
- `/storage/attachments/upload`
- `/kyc/liveness/video-proof`

首页 / 借款：

- `GET /portal/dashboard/summary`
- `/credit/application/offer`
- `/credit/application/acceptance`
- `/credit/application/payout-card`

还款 / 优惠券 / 采集：

- `/cashier/repayments/history`、`/credit/bills/detail`、`/cashier/repayment/token`、`/credit/bills/deferment`
- `/benefits/coupons/*`
- `/collector/materials/validation`、`/collector/materials/commit`

无 token：发短信、登录。  
可选 token：bootstrap、客服、首页、部分运营弹窗。  
`TakaAnalytics.track()` 是**空实现**，调用点保留，不再 POST `/telemetry/client/events`。AppsFlyer 未关。

无 token 以外的 POST JSON 都走加密。

---

# 三、业务规则（本阶段定稿）

## 3.1 KYC

四步：个人信息 → 身份 → 人脸活体 → 问卷调查。

**身份「直接填写」按钮**：按 `national_card_front_photo.required_flag`  
- `0` 显示  
- `1` 隐藏  
拍照 / 手填其它逻辑未改。

**问卷（第 4 步）提交：**

- **跳过**：界面不填任何默认值；请求里全部按 `0` 交（用户不可见）。
- **提交**：有选择就交选择的值；没选的只在 **payload** 里补 `0`，界面也不改。
- 身份 / 联系人 / 人脸提交规则没动。实现：`taka_kyc_survey_page.dart`、`taka_kyc_submit_mapper.dart`（仅 `isSurvey` 的 select）。

**进借款确认的两条路径不一样：**

- KYC 走完进 Matching：会 `clearSelection()`，offer **不带** `record_list`。
- 从首页进：会带选中产品的 `record_list`。

活体：release 包需能过正脸。曾修过初始化 / 双 loading。ProGuard 模板在 `proguard-rules.pro`（桌面 rules），本包当前靠 AGP 8.11.x，仓库里可不放该文件。

## 3.2 首页

接口：`GET /portal/dashboard/summary`，产品在 `product_collection`。

**日利率**：`daily_rate` 是小数。`0.0006` → 显示 **0.06%**。小于 `0.01` 先 ×100，去掉末尾 0。不要 `toStringAsFixed(1)` 截成 `0.0%`。

**已解锁产品天数**：优先 `service_day_total`（例：180），不是 `minimum_term_days`（91）。

**未解锁产品**：只显示名称 + 金额范围（`minimum_credit_limit`–`maximum_credit_limit`），**不展示天数和利率**。

优惠券 icon / 还款浮层看 `repayment_alert` 等字段。罚息：**只有逾期才展示**。

## 3.3 借款 / 还款 / 订单

- 确认页无收款账户点确认：toast「请先添加收款账户」。
- 优惠券：未选时文案是「优惠券」，不是「已使用优惠券」；还款 / 展期同步。
- 还款假数据 `debugPreviewRecords()` 已删。
- 银行卡相关带订单 id。

## 3.4 信息采集（字段已换新名）

Native `CapturePipeline` + Dart normalizer：**只认新 JSON key**，不再兼容旧名。  
采集内容、短信关键词过滤、权限 0/1 判断 **未改**，只换名字。

| 类别 | 新 key 示例 |
|------|-------------|
| 设备 | `hardware_identifier` / `platform_token` 等（此前已切） |
| 应用列表 | `software_title`、`bundle_namespace` … |
| 短信 | `payload_content`、`phone_number` … |
| 权限 | `has_geo_permission` … |
| 信封 | `device_submission`、`app_list_submission`、`message_submission` |
| 经纬度 | `geo_latitude`、`geo_longitude` |
| 上传回包 | 只认 `tracking_code` / `tracking_token` |

**必须完整重编安装 Android**，否则 Dart/Native 通道对不上，采集会空。  
后台若仍收旧 key，会对不上。  
首页 / 订单 / KYC schema 里大量 `新 ?? 旧` **没有在这次字段升级里扩删**。

---

# 四、Logo / 桌面图标

- 用 UI 新 1024 整图替换（含白边，不裁内容）。
- 自适应图标会再裁前景约 18%，`ic_launcher_foreground.png` 把整图放进 72/108 安全区，桌面才能看到白边。
- 各密度 `mipmap-*/ic_launcher.png` 只加了 **较小外圆角（约 12%）**，白边不裁。含 hdpi。
- **不要动** `drawable/ic_launcher_foreground.png`（除非明确要求改 Android 8+ 主屏）。
- Android 8+ 主屏走 `mipmap-anydpi-v26` 自适应图标；这些 PNG 主要给 Android 7 及以下，以及部分系统回退。
- App 内页面、启动页（`launch_background` / `splash_icon_blank`）不用这些 mipmap。
- 桌面图标要 **卸载重装** 才看得到。

---

# 五、Native

`PlatformBridge`：拨号、WhatsApp、邮箱、打开链接、GAID、Referrer、Android ID。业务行为保持原逻辑。

- Android ID 用字符串 `"android_id"` 读 `Settings.Secure`，不用 `@SuppressLint`。
- `namespace` 改过，不影响 `applicationId` / 登录 / MethodChannel；改 namespace 后需 **clean 编译**。
- Zalo：`openZalo` 仍走 `https://zalo.me/$digits`。
- 保留 scrcpy / `taka_dev_preview`。

---

# 六、验收清单

1. **加密**：登录、首页、KYC 提交，抓包应是 AES base64，且没有 `X-Disable-Enc-Body: true`。
2. **问卷**：选几项再提交，应是所选值；跳过界面仍空，请求全是 0。
3. **首页**：利率 0.06%；解锁产品天数用 `service_day_total`；锁定产品无天数。
4. **KYC 身份**：`required_flag` 控制「直接填写」。
5. **采集**：重装后上报新字段名。
6. **桌面图标**：卸载重装；Android 8+ 主屏看自适应图标。
7. **活体**：release 包正脸能过。
8. **借款确认**：无卡 toast；KYC 直达 vs 首页进，offer 是否带 `record_list`。

---

# 七、完结状态

开发侧可当本包阶段完结：`master` 干净，加密、问卷、首页利率/天数、采集新字段、logo 圆角均已提交。

仍依赖真机验收：加密、问卷跳过/提交、采集新字段、商店图标。后台采集若还收旧 key，要服务端一起切。
