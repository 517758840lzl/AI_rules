---
description: Flutter 借贷 App 模块划分与依赖方向 — Modular MVVM
globs: lib/**/*.dart
alwaysApply: false
---

# 模块架构（Modular MVVM）

按 **用户旅程** 分包，模块内自带 pages / controllers / models / api。  
不是 MVC / MVP。页面是 View，Controller/Notifier 是 ViewModel，Service+Model 是数据层。

## 推荐目录

```
lib/
├── app/                    # main、路由组装、全局注入
├── core/                   # 与业务无关：http、theme、storage、utils
│   ├── network/            # Client + ApiResponse + AES 工具（无业务 Model）
│   ├── theme/
│   ├── storage/
│   └── constants/
├── modules/
│   ├── onboarding/         # splash / privacy / permission / landing
│   ├── auth/               # 登录 OTP
│   ├── kyc/                # 资料 / 人脸 / survey
│   ├── wallet/             # 首页（不要叫 home 与 Tab 混淆）
│   ├── borrow/             # 选产品、确认借款、绑卡（不要叫 loan）
│   ├── orders/             # 订单 Tab + 详情 + 已还（合并旧 loans+orders）
│   ├── repay/
│   ├── account/
│   └── device_upload/      # 风控采集，横切，禁止反向依赖 pages
├── shared/widgets/
└── router/                 # 或 GetX 路由；与 go_router 不要两套并存
```

每个模块固定：

```
pages/  controllers/（或 providers/）  widgets/  models/  <module>_api.dart
```

## 依赖方向

```
pages → controllers → *_api → core/network
pages → widgets → core/theme
```

- `core/` **不放** 业务 JSON Model（拆到各模块 `models/`）
- 模块之间 **不 import 对方 pages**
- 跨模块跳转只走路由
- 登录态、Session 放 `core` 或全局 Controller，不要每个模块复制一份

## 状态管理（新项目二选一）

| | GetX | Riverpod |
|--|------|----------|
| 只上一次架、求快 | **优先** | 可用 |
| 复杂联动、要测 DI | 能做但易乱 | 更清晰 |
| 路由 | GetX 路由 **或** go_router，禁止混用 | 配 go_router |

同一项目不要 GetX + Riverpod 两套状态。

## 命名禁止

- 不要并列 `loan/` 和 `loans/`（借款 vs 订单列表）
- 不要把所有 Service 堆在 `core/network/`

## 刷新 / 缓存（首页等）

刷新时 **保留旧 data**，接口成功后再替换。详见 `network.md`。
