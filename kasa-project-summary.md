# Kasa Loan 详细项目总结

> 仓库：`GH-KasaLoan` · 加纳借贷 · `com.app.kasaloan` · API `appId: 1GACQOPB`  
> 本文档到 **接口 path、请求/响应 JSON key、页面展示字段来源** 级别。  
> **Path 说明**：文档中的接口 path 均为 **原始地址**（`api_endpoints.dart` 行尾注释）；代码内实际请求使用混淆 path（`/kl/...`）。  
> 关联：`kasa-release-workflow.md`；工程约定见同目录 `project-conventions.md` 等。

---

# 零、配置常量（换包先改这里）

| 配置项 | 文件 | 当前值 |
|--------|------|--------|
| API Base | `AppConfig.productionBaseUrl` | `https://www.quantyratechnology.com/api` |
| appId（公共参数） | `AppConfig.apiAppId` | `1GACQOPB` |
| Android applicationId | `AppConfig.apiPackageName` | `com.app.kasaloan` |
| AES Key | `AppConfig.aesKey` | `AOkwO3YsZYD1c7dt` |
| 加密 Header Key | `AppConfig.encryptionHeaderKey` | `xkDAhMjRa6KUB6vx` |
| 加密 Header Value | `AppConfig.encryptionHeaderValue` | `YUhGmjASPhP3fO6g` |
| Token Header 原名 | `AppConfig.originalHeaderToken` | `token` |
| Header 混淆表 | `AppConfig.headerKeyMap` | `{}`（空，未混淆） |
| 会话失效业务码 | `AppConfig.sessionExpiredCodes` | `600928`, `600929`, `600908` |
| 上传状态查询 codes | `AppConfig.fetchDataCodes` | `device`, `applist`, `sms`, `location` |

---

# 一、应用流程（路由级）

## 1.1 路由表

| Path | 页面 | 需登录 |
|------|------|--------|
| `/splash` | SplashPage | 否 |
| `/permission` | PermissionDeclarationPage | 否 |
| `/login` | LoginPage | 否 |
| `/support` | CustomerServicePage | 否 |
| `/home` | HomePage（Home/Loans/Me 三 Tab） | 是 |
| `/kyc/step1` | KycStep1Page | 是 |
| `/kyc/step2` | KycStep2Page | 是 |
| `/kyc/step3` | KycStep3Page | 是 |
| `/kyc/survey` | KycSurveyPage | 是 |
| `/home/loan-confirm` | LoanConfirmPage | 是 |
| `/loan/detail` | OrderDetailPage（extra=`orderNo`） | 是 |
| `/coupons` | MyCouponsPage | 是 |

## 1.2 Splash 分支

```
FirstLaunchStore.hasCompletedOnboarding?
  否 → /permission
  是 → TokenStore.isLoggedIn?
         否 → /login
         是 → fetchReferrerToBaseArgs + PostLoginService.completeAfterLogin
                → 冷启动 fromColdStart=true → /home
                （登录流程 fromColdStart=false 且 KYC 未完成 → /kyc/step1）
```

并行：`DeviceSyncService.syncInBackground()`（已登录时）

## 1.3 KYC 步骤判定（UserStatus）

| 字段（JSON） | Getter | 含义 | 未完成跳转 |
|--------------|--------|------|------------|
| `person_status` | `isPersonDone` | 个人信息 | `/kyc/step1` |
| `contact_status` | `isContactDone` | 联系人 | `/kyc/step1` |
| `ocr_status` | `isOcrDone` | OCR/人脸 | `/kyc/step2` |
| `card_status` | `isCardDone` | 绑卡/MoMo | `/kyc/step3` |
| `questionStatus` | `isQuestionDone` | 问卷 | `/kyc/survey`（`surveySwitch` 开） |

`KycRouteResolver.isStep1Complete`：`baseInfo.hasCompletedPersonInfo` 或 `(isPersonDone && isContactDone)`。

---

# 二、网络层机制

## 2.1 调用链

```
Widget/Notifier → XxxApi.method() → ApiClient.get/post/postGzip/upload
  → _send：merge BaseArgs → 加密 → http → 解密 → ApiResponse.fromJson
```

Provider 注册：`lib/core/network/network_providers.dart`

## 2.2 公共参数 BaseArgs.toMap()（每个请求自动合并）

| JSON Key | 来源 | 说明 |
|----------|------|------|
| `appId` | `AppConfig.apiAppId` | 固定 `1GACQOPB`（已替代 `pkg_name`） |
| `app_version` | `package_info.version` | 三字段同值 |
| `appversion` | 同上 | |
| `version` | 同上 | |
| `timestamp` | `DateTime.now().millisecondsSinceEpoch` | |
| `appsFlyerId` | AF SDK UID / 缓存 / `AppConfig.appsFlyerId` | |
| `referrer` | Play Install Referrer（非空才传） | Splash 写入 |
| `user_id` | 登录后 TokenStore | |
| `loginStaticKey` | 登录 token | Header 也用 `token` |

- **GET**：合并到 query
- **POST / postGzip / upload**：合并到 body 或 form fields

## 2.3 Token 策略

| 策略 | Path |
|------|------|
| **forbidden** | `/register/app/sendSms`, `/login/v2/smsLogin` |
| **optional** | `/app/config`, `/app/contactUs`, `/app/switchConfig`, `/comm/log-collection`, `/comm/downoknotify`, `/country/config`, `/marketing/popup` |
| **required** | 其余全部 |

401 或 `600928/600929/600908` → 清 Token/BaseArgs/GlobalData → 跳登录。

## 2.4 响应壳

```json
{ "code": "200", "message": "...", "data": ... }
```

- 成功：`code == "200"` 或 `"201"`
- `data` 也可能是 `result` 字段（解析兼容）
- `data` 为加密字符串时先 AES 解密再 parse

## 2.5 加密（POST JSON）

| 项 | 值 |
|----|-----|
| 算法 | AES-CBC + PKCS7 |
| Key 派生 | `base64(utf8(aesKey)).toLowerCase()` → `Key.fromUtf8` |
| IV | `IV.fromUtf8(aesKey)` |
| 明文 | 完整业务 body（已含 BaseArgs）的 JSON 字符串 |
| 密文 body | `{"data":"<base64>"}` |
| 标识 Header | `xkDAhMjRa6KUB6vx: YUhGmjASPhP3fO6g` |

**不加密的请求**：GET、postGzip、multipart upload、postForm。

实现：`lib/core/utils/crypto_utils.dart` + `api_client.dart` `_shouldEncryptRequest`。

## 2.6 Path 规范

- 代码内正式 path 写在 `api_endpoints.dart`（混淆 path，如 `/kl/verification/send-code`）
- **文档与联调使用原始 path**（行尾注释，如 `/register/app/sendSms`）
- 禁止在业务代码写死混淆前 path

---

# 三、完整接口字典

> 下列「业务 Body」不含 BaseArgs；实际发出时 BaseArgs 已 merge。  
> 「HTTP」= ApiClient 方法。

---

## 3.1 认证 `UserAuthApi`

### POST `/register/app/sendSms` — 发 OTP

| 项 | 内容 |
|----|------|
| Token | forbidden |
| 业务 Body | `phone`: String（API 格式，含区号处理） · `type`: `"2"` |
| 响应 | 无 data 解析 |

### POST `/login/v2/smsLogin` — 登录

| 项 | 内容 |
|----|------|
| Token | forbidden |
| 业务 Body | `phone` · `vcode`（OTP） · `referrer` |
| 响应 data `LoginData` | |

| JSON Key | Model 字段 | 用途 |
|----------|------------|------|
| `signKeyToken` | token | TokenStore + BaseArgs.loginStaticKey |
| `user_id` | userId | TokenStore + BaseArgs.user_id |
| `check` | check | TokenStore |
| `register` | isRegistered | 是否新注册 |
| `phone` | phone | |
| `realName` | realName | |

### POST `/login/loginOut` — 退出

| 业务 Body | `user_id` · `token` |

---

## 3.2 公共配置 `CommonApi`

### POST `/app/config` — App 配置

| 响应 `AppConfigData.feedbackPopupConfig` | |
| `title` · `content` · `confirmButtonText` · `position` | 评价弹窗 |

### POST `/app/switchConfig` — 功能开关

| 响应 `SwitchConfig` | |
| `surveySwitch` | 问卷是否启用 |
| `faceSwitch` | 人脸 |
| `openAlbumSwitch` | 相册选图 |
| `cancelPopupSwitch` | 借款确认取消挽留 |
| `feedbackPopupConfigSwitch` | 评价弹窗 |
| `mustUploadIdCardFront` | 必须上传证件 |
| `repayPopupSwitch` | 还款弹窗 |
| `repayRollover` | 展期还款 |

### POST `/app/contactUs` — 客服

| 响应 `ContactInfo` | `phone` · `email` · `additionalContactInfos[]{name,value}` |

### POST `/country/config` — 国家/钱包前缀

| 响应 | `country.code/country/countryCode/phoneNumberRegex/phoneNumberLength` |
| | `walletPrefixMapping[]{prefix,walletCode,walletName}` |

### POST `/marketing/popup` — 首页营销弹窗

| 响应 `MarketingPopupData` | |
| `showPopup` · `type`（`SETTLED`/`COUPON`） · `withdrawAmount` |
| `couponList[]` → VoucherDto（同 Coupon 字段） |

### POST `/comm/log-collection`

| Body | `message` |

### POST `/comm/downoknotify`

| Body | `uuid` · `download_time` |

---

## 3.3 用户资料 `UserProfileApi`

### POST `/user/queryUserBase`

| 响应 `UserBaseInfo` | |
| `user_id` · `mobile` · `real_name` · `no_ktp` · `pkg_name` · `personInfoStatus` · `idType` · `secAccount` · `custId` |

**UI**：Me Tab 姓名/手机；PostLogin 缓存 GlobalData。

### POST `/user/v2/userStatus`

见 §1.3 UserStatus 字段表。

### POST `/user/dict`

| 响应 `DictData` 数组 key | 项结构 |
|--------------------------|--------|
| `Education[]` · `Marry[]` · `WorkPosition[]` · `IncomeType[]` · `FamilyRelation[]` · `HousingType[]` · `CustomerType[]` | `{id,name}` |

### POST `/query/queryRegion`

| Body | 可选 `address_no`（查下级地区） |
| 响应 | `[{parent_id,address_no,address_name}]` |

### POST `/query/bankcode`

| Body | `pay_type`: `"1"`（默认） |
| 响应 | `[{bank_code,bank_alias,bank_name,bank_icon}]` |

### POST `/user/queryUsercard`

| 响应 `BankCard` | `bank_code` · `bank_name` · `card_no` · `card_phone` · `card_hold_name` · `card_type` |

### POST `/user/userCard`

| Body | 透传 card map |

### POST `/user/userInfoBatch` — KYC 批量提交

| Wrapper Key | 嵌套 JSON Keys（App 实际使用） |
|-------------|----------------------------------|
| `baseInfo` | `home_region_1`, `home_region_1_value`, `home_region_2`, `home_region_2_value`, `education`, `marital_status`, `real_name`, `first_name`, `middle_name`, `last_name`, `no_ktp`, `whatsapp`, `ocrStatus` |
| `workInfo` | `position`, `income_type` |
| `contactInfo` | `name_relation_1`, `phone_relation_1`, `name_relation_2`, `phone_relation_2`, `name_relation_3`, `phone_relation_3` |
| `cardInfo` | `bank_code`, `bank_name`, `card_no`, `card_phone` |

### POST `/user/userMediaSingle` — multipart

| Form | `file_type`（`'20'`人脸 / `'1'`证件） · `file` · 可选 `application_id` |
| 响应 | raw `data` Map（含上传 URL/path） |

---

## 3.4 首页 `HomeApi`

### POST `/loan/application/home/aggregate` — 首页聚合

| 响应 `HomeAggregateData` | |
| **homePageConfig** | `duration`, `loanMaxAmount`, `loanMinAmount` |
| **mchListWithStatusMap** | `isNew`, `mchList[]` → Order |
| **orderHomeInfo** | `approvalResultCount`, `haveOverdue`, `haveWithdraw`, `overdueAmount`, `pendingRepaymentCount`, `pendingWithdrawCount`, `repayAmount`, `withdrawableAllAmount`, `withdrawableAmount`, `withdrawableTimes`, `clearPopupCountdown` |
| **appHomePageCouponVO** | `haveCoupon` |

### POST `/loan/mch`

| 响应 | `isNewLoan`, `productList[]{mchId,mchName,logo,mchAmount,mchPeriod,mchRate}` |

### POST `/v3/loan/application/statistics`

| 响应 `[{amount,count,status,statusName}]` | Hero 卡片 + 订单 Tab 默认选中 |

---

## 3.5 借款 `LoanOrderApi`

### POST `/loan/saas/confirmV2`

| Body | `mchId`: int |
| 响应 `LoanConfirmResp` | |

| JSON Key | UI（确认借款页） |
|----------|------------------|
| `amount` | Hero 借款金额 |
| `amount2Account` | 到账金额 |
| `paymentAmount` / `pay` | 应还总额 |
| `duration` | 期限 badge |
| `ratePercent` → `rate` | 利率 badge |
| `mchName` | 产品名 |
| `bankName` / `cardNo` | MoMo 账户区 |
| `risk` · `pay` · `service` | 各项费用 |
| `couponList` / `couponInfo` | 优惠券 |
| `haveCoupon` / `showCoupon` | 是否展示券 |

### POST `/loan/apply`

| Body | `mchIds`: int[] |
| 响应 | `Transaction{num,type}` |

### POST `/loan/application/submit` — 确认提交

| Body | `mchId` · 可选 `couponNo` |
| 响应 | `LoanApplication{loanId,mchLine}` |

### POST `/loan/cancelapp/v2`

| Body | `loanId` |

### POST `/loan/config`

| 响应 | `cancelSeconds`, `retainSeconds`（自动确认倒计时） |

### POST `/getMoney` · POST `/application/submit/apply`

| 响应 | `Transaction` |

---

## 3.6 订单 `OrderApi`

### POST `/v3/loan/application/list` — 订单列表

| Body | `appShowStatusList`: int[] |

**Tab 与 appShowStatus 映射**（不受 path 混淆影响）：

| Tab | appShowStatusList |
|-----|-------------------|
| 还款 Repay | `[4, 6]` |
| 审批 Review | `[1, 2, 3, 7, 101, 102]` |
| 提现 Withdraw | `[99, 5, 8]` |

| 响应 `Order[]` 主要字段 | 列表/详情 UI |
|-------------------------|--------------|
| `orderNo` | 跳转详情 |
| `orderType` | 状态 badge、布局分支（字符串，见 LoanStatus） |
| `appShowStatus` | Tab 分组（int） |
| `mchName` · `logo` | 标题、图标 |
| `orderContractAmount` | 合同金额 |
| `orderRemainingRepayableAmount` | 待还（还款 Tab 优先） |
| `orderDueRepaymentAmount` | 到期应还 |
| `orderContractTerm` | 期限 |
| `orderOverdueDays` | 逾期天数 badge |
| `orderRemainingRepaymentDays` | 剩余还款天数 |
| `orderNetAmount` | 到账 |
| `orderServiceFee` · `orderAuditFee` · `orderTechnicalFee` | 费用明细 |
| `orderApplyTime` · `orderDueRepaymentTime` | 申请/到期日 |
| `orderDailyInterestRate` | 日利率 badge |
| `accountBankName` · `accountBankNumber` | 收款账户 |
| `orderRepaymentType[]` | 展期/Defer 还款 |
| `couponInfo` | 优惠券调整后费用 |
| `nextApplyTime` | 拒绝后再申请天数 |

### POST `/v3/loan/application/detail`

| Body | `orderNo` |
| 响应 | 同上 Order 全字段 |

### POST `/repay/genTempRepayToken`

| Body | `busiId` · `amount` · `vaType` · 可选 `orderRepaymentMethod` |
| 响应 | `{token, repayH5Url}` → WebView 还款 |

### POST `/loan/saas/once/withdrawalV3` — 提现

| Body | `busiNo` · 可选 `couponNo` |

### POST `/loan/application/checkSettled`

| Body | `busiNo` |
| 响应 | `{isSettled, planStatus, realReachTime}` |

---

## 3.7 优惠券 `CouponApi`

### POST `/coupons/loan/available-list-popup`

| Body | `status`（默认 `UNUSED`）· 可选 `name` · `busiId` |
| 响应 | `showPopup`, `couponList[]`, `type`, `withdrawAmount` |

**Coupon 字段 → UI**：

| Field | UI |
|-------|-----|
| `templateName` | 券标题（接口原文，不翻译） |
| `discountAmount` | 金额 |
| `expireTime` | 过期时间 |
| `instructions` | 说明（接口原文） |
| `couponNo` | 核销/提交 |

### POST `/coupons/check`

| Body | `couponNo` · 可选 `busiId` |
| 响应 | `success`, `errorMsg`, `newFee`, `newPayFee`, `newRiskFee`, `newServiceFee`, `newReceivedAmount` |

### POST `/coupons/withdraw/apply` · `/coupons/withdraw/batch` · `/user-center/coupons/max-discount`

见 `coupon_api.dart`。

---

## 3.8 问卷 `SurveyApi`

### GET `/survey/get`

| Query | `userId` + BaseArgs |
| 响应 `SurveyTemplate` | `templateCode`, `templateName`, `templateDesc`, `questions[]`, `savedAnswers`, `canSkip`, `isLastStep` |
| Question | `questionCode`, `questionTitle`, `questionDesc`, `questionType`, `options[]{value,text}` |

### POST `/survey/submit`

| Body | `templateCode`, `loanApplicationId`, `answers`: Map<questionCode, value> |

### POST `/survey/skip`

| Body | `templateCode`, `loanApplicationId` |

---

## 3.9 风控上传 `UploadApi`

### POST `/fetch/query/upload-status`

| Body | `codes`: `["device","applist","sms","location"]` |
| 响应 | `[{code,hasData,lastUploadTime,needUpload}]` |

### POST `/fetch/user/message` — **gzip，不 AES**

| Body | `record`: `[{other_mobile,other_name,time,type,content}]` · `uuid` |

### POST `/fetch/user/appList` — **gzip**

| Body | `record`: `[{name,packageName,firstTime,lastTime,systemApp}]` · `uuid` |

### POST `/fetch/user/position`

| Body | `record`: `[{position_x,position_y,location}]` · `uuid` |

### POST `/fetch/user/device`

| Body | `record`: `[{brands,mobile_model,sdk_version,android_version,fingerprint,resolution,density,gaid,isUsingProxyPort,isVpnConnected,isUsbDebug,isMockLocation}]` · `uuid` |

---

## 3.10 埋点 `EventApi`

### POST `/label/event/submit`

| Body | `trackerName` · `appName`（包名 `com.app.kasaloan`）· `eventPage` · `eventLabelList[]` |
| eventLabelList 项 | `eventKey`, `eventType`, `eventValue`, `completeTime` |

---

# 四、订单状态字符串（orderType / statistics.status）

| 常量 | 字符串值 | 典型 UI |
|------|----------|---------|
| orderStatusOverdue | `overdue` | 逾期 Hero/卡片 |
| orderStatusRepayment | `repayment` | 还款中 |
| orderStatusUnderReview | `underReview` | 审核中 |
| orderStatusAuditing | `auditing` | 审批 |
| orderStatusWithdraw | `withdraw` | 待提现 |
| orderStatusReleasing | `releasing` | 放款中 |
| orderStatusReleaseFailed | `releaseFailed` | 放款失败 |
| orderStatusReject | `reject` | 拒绝 |
| orderStatusRejectApply | `rejectApply` | 申请被拒 |
| orderStatusCanceled | `canceled` | 取消 |
| orderStatusUserCanceled | `userCanceled` | 用户取消 |
| orderStatusCleared | `cleared` | 已结清（Hero 忽略） |

---

# 五、逐页面：接口 + 字段 + 展示

## 5.1 Splash

| 数据 | 来源 | UI |
|------|------|-----|
| 版本号 | `PackageInfo.version` | `AppStrings.splashVersionLabel(version)` |
| 进度 | 本地动画 | 进度条 |
| Referrer | `getInstallReferrer` → BaseArgs | 无 UI |
| 下一页 | FirstLaunchStore / Token / PostLogin | 路由 |

## 5.2 权限页

**无接口**。文案全部 `AppStrings`：`cameraPermissionTitle/Desc`、`smsPermissionTitle/Desc`、`locationPermissionTitle/Desc`、`deviceInfoTitle/Desc`、`appListPermissionTitle/Desc`。

## 5.3 登录页

| 操作 | 接口 | 请求字段 | UI 反馈 |
|------|------|----------|---------|
| 发 OTP | send-code | `phone`, `type:2` | 倒计时 `loginCountdown(n)` |
| 登录 | verify-code | `phone`, `vcode`, `referrer` | 失败 toast `response.msg` |
| 成功后 | PostLogin 链 | 见 §1.2 | 跳转 home/kyc |

静态：`loginMomoLabel`, `loginOtpLabel`, `loginSubmit`, `loginPhoneInvalid` 等。

## 5.4 首页 Home Tab

### 加载接口（HomeNotifier.loadAll）

| 接口 | 写入 State | 用途 |
|------|------------|------|
| getHomeAggregate | `homeAggregate` | Hero 额度、产品列表、新客 |
| getLoanStatistics | `statistics` | Hero 状态卡片、小状态条 |
| getUserStatus | `userStatus` | KYC/静默申请判断 |
| getSwitchConfig | GlobalData | 开关 |
| getMarketingPopup | `marketingPopup` | 结清/券弹窗 |
| applyLoan（条件） | 刷新 aggregate | 静默申额 |

### Hero 大卡片（home_hero_resolver → home_hero_header）

| 展示字段 | 取值逻辑 |
|----------|----------|
| `amountLabel` | 新客默认可借 · 三态（审核/放款/失败）用 `AppStrings.loanListLoanAmount` · 其余 `homeBorrowableAmountLabel` 等 |
| `maxAmountText` | `HomeFormatters.ghsAmount(homePageConfig.loanMaxAmount)` 或 statistics 对应 status 的 `amount` |
| `actionLabel` | 按 `actionKind` 映射 AppStrings（如 `homeUnderReviewStatus`, `homeQuotaGeneratingAction`） |
| `actionKind` | `none/continueKyc/confirmLoan/generating/applyQuota/withdrawAll/underReview/openLoansTab` |
| `hintText` | `orderHomeInfo.withdrawableTimes` → `homeWithdrawRemainingTimes(times)`；generating → `clearPopupCountdown` |
| `loansTabIndex` | 跳转 Loans Tab：0 还款 1 审批 2 提现 |
| `detailOrderType` | 跳转列表并筛某 orderType |

**点击**：`home_hero_actions.dart`（确认借款→loan-confirm，openLoansTab→切 Tab+筛状态，generating→审批 Tab 等）。

### 产品卡片列表

| UI | 字段 |
|----|------|
| 名称 | `Order.mchName`（空则 `homeProductFallbackName`） |
| Logo | `Order.logo` |
| 金额 | `Order.mchAmount` / `mchLoanMaxAmount` |
| 期限 | `Order.mchPeriod` → `HomeFormatters.loanTermLabel` |
| 锁/申请 | `borrowable`, `hasPendingOrder` |

### 小状态卡片（home_status_card_presentation）

按 `OrderStatisticsItem.status` + `count` 展示，文案 AppStrings；**与大 Hero 分离**。

## 5.5 订单 Tab（Loans）

| 操作 | 接口 | Body |
|------|------|------|
| 默认 Tab | getLoanStatistics | `{}` |
| 拉列表 | getLoanHistory | `appShowStatusList` 按 Tab |

| 卡片 UI | Order 字段 |
|---------|------------|
| 标题 | `mchName` |
| 金额标签 | 按 `orderType`：`loanListRepaymentAmount` / `loanListLoanAmount` / `loanListMaxBorrowable` |
| 金额值 | `orderRemainingRepayableAmount` 或 `orderContractAmount` 或 `mchLoanMaxAmount` |
| 状态 badge | `orderType` → AppStrings `loanListStatus*` |
| 逾期/剩余天 | `orderOverdueDays`, `orderRemainingRepaymentDays` |
| 操作按钮 | 提现/再申请/客服 — 按 orderType |

## 5.6 确认借款 LoanConfirm

| 阶段 | 接口 |
|------|------|
| 进入 | confirmLoan(mchId) → LoanConfirmResp |
| 配置 | getLoanConfig → cancelSeconds 倒计时 |
| 选券 | getAvailableCoupons / checkCoupon |
| 提交 | submitLoan(mchId, couponNo?) |
| 取消 | cancelLoan(loanId) |

| UI 区块 | 响应字段 |
|---------|----------|
| Hero 金额 | `amount` |
| 期限/利率 badge | `duration`, `rate` |
| 费用网格 | `amount2Account`, `paymentAmount`, `risk`, `pay`, `service` |
| MoMo | `bankName`, `cardNo` |
| 自动确认 | `countdown` ← cancelSeconds |
| 券后费用 | CouponCheckResult.new* 字段 |

## 5.7 订单详情 OrderDetail

| 操作 | 接口 |
|------|------|
| 加载 | getLoanDetail(orderNo) |
| 提现 | withdrawal(busiNo, couponNo?) |
| 还款 | genRepayToken → WebView |

布局按 `orderType` 三分：还款态 / 提现态 / 放款中态。字段映射见 §3.6 Order 表 + `order_detail_presentation.dart`。

## 5.8 KYC Step1

| 操作 | 接口 | 提交 key |
|------|------|----------|
| 字典 | getReferenceDict | — |
| 省市区 | queryRegion / queryRegion(parentNo) | home_region_* |
| 提交 | submitUserInfoBatch | baseInfo + workInfo + contactInfo |

Picker 展示：`DictItem.name`（接口原文）。标签：AppStrings `kycStep1*`。

## 5.9 KYC Step2

| 操作 | 接口 | 说明 |
|------|------|------|
| 上传脸 | uploadMedia file_type=20 | multipart |
| 上传证 | uploadMedia file_type=1 | |
| 提交 | submitUserInfoBatch baseInfo | first/middle/last_name, no_ktp, whatsapp, ocrStatus=1 |

## 5.10 KYC Step3

| 操作 | 接口 |
|------|------|
| 预填 | queryUserBase.mobile, queryUserCard |
| 运营商 | queryBankList + countryConfig.walletPrefixMapping |
| 提交 | submitUserInfoBatch cardInfo |
| 后 | DeviceSyncService.syncAll |

## 5.11 问卷

| UI | 来源 |
|----|------|
| 题目标题 | `questionTitle`（API 原文） |
| 选项 | `options[].text` |
| 提交 | answers[questionCode]=value |

## 5.12 优惠券列表

| UI | Coupon 字段 |
|----|-------------|
| 标题 | `templateName` |
| 金额 | `discountAmount` |
| 说明 | `instructions` |
| 过期 | `expireTime` |

## 5.13 Me Tab

| UI | 来源 |
|----|------|
| 姓名 | queryUserBase.real_name / GlobalData.userName |
| 手机 | mobile（掩码） |
| 退出 | loginOut |

---

# 六、Android 原生采集

**Channel**：`com.app.kasaloan/device`

| Method | Java | 返回字段 |
|--------|------|----------|
| readSmsInbox | QuantyraSignalHub.pullMessageArchive | other_mobile, other_name, time, type, content |
| readInstalledApps | enumerateLaunchables | name, packageName, firstTime, lastTime, systemApp |
| readGeoSnapshot | resolveCoordinateEnvelope | position_x, position_y, location |
| collectSystemProfile | assembleTerminalFingerprint | brands, mobile_model, sdk_version, android_version, fingerprint, resolution, density, gaid, isUsingProxyPort, isVpnConnected, isUsbDebug, isMockLocation |
| getInstallReferrer | readStoreAttributionToken | String → BaseArgs.referrer |
| getDeviceUuid | Settings.Secure.ANDROID_ID | |
| hasReadSmsPermission / requestReadSmsPermission | 权限 | |
| hasCoarseLocationPermission / requestCoarseLocationPermission | 权限 | |

定位优先级：Fused 实时 → Fused 缓存 → NETWORK 单次 → GPS 单次 → lastKnown。

---

# 七、全局缓存

| 组件 | Key/字段 | 内容 |
|------|----------|------|
| TokenStore | token, userId, isCheck | 登录态 |
| UserProfileStore | userName, userMobile, userIdNumber | 用户展示缓存 |
| FirstLaunchStore | onboarding 完成 | |
| GlobalDataService | userStatus, switchConfig, appConfig, referenceDict, isNew, userName... | 内存 |
| SharedPreferences | af_uid, referrer, read_sms_denied | 归因/权限 |

---

# 八、文案规则

- **静态 UI**：`lib/core/l10n/app_strings.dart`
- **接口驱动**：templateName、instructions、survey questionTitle/optionText — **原样展示**
- **模板+参数**：`homeRejectReapplyHint(days)`, `loanConfirmLoanTerm(days)`, `myCouponsExpire(date)`

---

# 九、换包 Checklist

- [ ] productionBaseUrl
- [ ] apiAppId
- [ ] aesKey + encryptionHeaderKey/Value
- [ ] api_endpoints 全部 path
- [ ] headerKeyMap（若渠道混淆 header）
- [ ] applicationId 与 apiPackageName 一致
- [ ] AppsFlyer analyticsDevKey
- [ ] 隐私政策 URL
- [ ] 真机：登录加密、SMS/App/定位上传、Referrer、Hero/列表状态

---

# 十、关键文件速查

| 用途 | 路径 |
|------|------|
| 配置 | `lib/core/config/app_config.dart` |
| 全部 path | `lib/core/network/api_endpoints.dart` |
| HTTP+加密 | `lib/core/network/api_client.dart` |
| 公共参数 | `lib/core/network/base_args.dart` |
| 各域 API | `lib/core/network/*_api.dart` |
| 模型 | `lib/core/network/models/*.dart` |
| 路由 | `lib/router/app_router.dart` |
| 登录后 | `lib/service/post_login_service.dart` |
| 首页数据 | `lib/features/home/home_notifier.dart` |
| Hero | `lib/features/home/home_hero_resolver.dart` |
| 订单 Tab | `lib/features/home/loan_list_provider.dart` |
| 文案 | `lib/core/l10n/app_strings.dart` |
| 原生 | `QuantyraSignalHub.java`, `MainActivity.kt` |

---

*详细版 · 随接口/字段变更请同步 §零、§三、§五。*
