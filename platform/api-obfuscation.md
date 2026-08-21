---
description: 仅当后端混淆 path/json key 时启用 — 禁止明文 apiKey 做业务分支
globs: lib/**/*.dart
alwaysApply: false
---

# API 字段混淆规范

> **新项目默认不要拷贝本文件。** 仅当后端对 path / Header / json key 做混淆时，拷到 `.cursor/rules/` 并改成 alwaysApply。  
> 文中 `ApiEndpoints`、订单 `appShowStatusList` 是 **Kasa 示例**，必须换成 **本项目** 的 path 与状态码。

上线渠道若混淆 **请求 path**、**Header key**、**jsonParam 的 key**：
**业务字段 `code` 通常不变**，作为稳定标识。无混淆时 path 明文写在 `ApiRoutes` 即可。

## 禁止

- 用明文 `field.apiKey == 'id_card_back_image'` 等做 UI / OCR / 校验分支
- 在业务代码写死混淆前的 API path 或 header 名（path 应写在 [ApiEndpoints]；header 走 `headerKeyMap`）
- 仅依赖 `KycFieldCodes.apiKeys` 文档映射覆盖接口真实 key

## 必须

| 场景 | 用什么 |
|------|--------|
| 选图、OCR 回填、字段展示/校验 | **优先 `entries[].code`**，再兜底 `apiKey` |
| `submitAcpInfo` / `jsonParam` 提交 | **接口下发的 `field.apiKey`**（混淆后 key） |
| path | **正式 path 直接写在 [ApiEndpoints]**（如 `/mk/verification/send-code`），注释标 `// 测试: /register/app/sendSms`；**不用 `pathMap`**；日志用 [ApiEndpoints.testPath] |
| header | **`ApiConfig` + `headerKeyMap`**（token 等） |
| 请求体 AES | **[AppConfig.aesKey]** + **[AppConfig.encryptionHeaderKey/Value]**；POST JSON 加密为 `{"data":"<base64>"}`；multipart / gzip / GET 不加密 |

封装 `isXxxField(code, apiKey)`：`code` 优先，`apiKey` 仅兼容 mock / 未混淆环境。

## 示例

```dart
// ❌ BAD — 混淆后永远匹配不上
if (field.apiKey == 'id_card_back_image') {
  return AcquisitionRes.imgUploadPlaceholderBack;
}

// ✅ GOOD
if (field.code == KycFieldCodes.idCardBackUrl) {
  return AcquisitionRes.imgUploadPlaceholderBack;
}
if (KycFieldCodes.isIdCardBackField(field.code, field.apiKey)) {
  return AcquisitionRes.imgUploadPlaceholderBack;
}

// ✅ 提交仍用接口 key
SubmitAcpParamItem(key: field.apiKey, value: value);
```

## 订单列表（不受 key 混淆影响）

`POST /v3/loan/application/list` 用 **`appShowStatusList`（int 数组）** 区分 Tab，定义在 `AppConstants`：

- 还款 `[4, 6]`
- 审批 `[1, 2, 3, 7, 101, 102]`
- 提现 `[99, 5, 8]`

公共参数（`user_id`、`loginStaticKey` 等）由 `BaseArgs.toMap()` 自动合并，业务 body 只传 `appShowStatusList`。
