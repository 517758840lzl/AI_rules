---
description: 网络层 — 官方 http、自封装 Client、AES、刷新保留旧数据
globs: lib/**/*.{dart},lib/core/network/**
alwaysApply: false
---

# 网络

## 库

- 使用官方 **`http`**，版本号写死，**不用 Dio**（除非项目已选定 Dio）
- 业务不直接 `http.get`：统一走 `HttpClient` / `ApiClient` 封装（超时、Header、加解密、401）

## Client 职责

- GET / POST JSON / form / multipart 上传
- Header：token、渠道、设备信息 — 映射表放 `ApiConfig`，业务代码不写死混淆前的 header 名
- POST JSON 若后端要求 AES：body 为约定格式（常见 `{"data":"<base64>"}` 或纯 base64，**以本项目文档为准**）
- GET / multipart 通常不加密
- 401：清 session、跳登录；不要在每个 Page 复制一套

## 业务 API 放哪

- `core/network/` 只放 Client + 通用 Response
- 各模块 `*_api.dart` 调 Client，Model 放该模块 `models/`

## 刷新策略（首页 / 列表）

```
开始刷新 → isLoading=true，不清空 data
成功     → 整份替换 data
失败     → 已有缓存则保留；仅首次无数据才空/错误页
```

禁止：`refresh()` 里 `clearData: true` 导致金额闪 0。  
「正在请求」用 in-flight 标记，不要用 `isLoading` 挡住冷启动第一次请求。

## 错误

- 展示接口 `msg` 或 `AppStrings` 已有文案
- 不要为了「好看」编默认文案盖住空数据

## 混淆

仅当后端混淆 path / json key 时启用 `api-obfuscation.md`。  
无混淆：path 明文写在 `ApiRoutes`，业务用稳定字段（如 `code`）。
