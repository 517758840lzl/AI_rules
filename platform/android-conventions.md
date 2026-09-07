---
description: Android 模块约定 — SDK、applicationId、线程异步、ML Kit R8
globs: android/**/*
alwaysApply: false
---

# Android 模块约定

> 拷到新项目后把 **Application ID** 改成真实包名。

## SDK

- **`minSdk = 24`**
- **`targetSdk` 不低于 36**：`maxOf(36, flutter.targetSdkVersion)`
- **`compileSdk` 不低于 36**：`maxOf(36, flutter.compileSdkVersion)`

## Application ID

- **Release**：`<YOUR_APPLICATION_ID>`（如 `com.example.app`）
- **Debug / 测试**：独立 ID，例如 `applicationIdSuffix = ".test"`
- 不得用正式 ID 打测试包上架/联调混淆商店

## Kotlin

- **禁止** `object` 当业务单例
- **允许** `object` / `companion object` 只放常量（Channel 名、Request Code、SP Key）
- Activity / Service / Handler 用普通 **`class`**

## 线程 / 异步

> Android 主线程负责 UI；任何可能阻塞的操作（网络、磁盘 IO、数据库、图片解码、复杂计算）必须在后台执行。  
> **核心原则：禁止裸线程，优先结构化并发，任务必须能取消、必须跟生命周期绑定。**

### 基本规则（必须遵守）

- **UI 更新只能在主线程**（Main / UI Thread）
- **禁止** 在主线程做：网络请求、读写文件/数据库、大 JSON 解析、图片压缩/解码、同步等待锁
- **禁止** 业务代码裸用 `new Thread()`、`Thread { }`、`Thread.start()` 处理页面/业务逻辑
- **禁止** 在子线程直接改 View / 调 `setText` / 更新 LiveData 未切回主线程
- Activity / Fragment **销毁后**，对应异步任务必须能 **停止或不再回调 UI**（防泄漏、防 NPE）

### 为什么不推荐 `new Thread()`

| 问题 | 说明 |
| --- | --- |
| 生命周期无关 | Activity 已 `finish()`，线程仍可能继续跑并持有引用 → **内存泄漏** |
| 难取消 | 页面返回、旋转屏幕、用户取消时，裸线程没有统一取消机制 |
| 回主线程麻烦 | 需手写 `runOnUiThread` / `Handler`，易漏、代码分散 |
| 异常难管 | 未捕获异常可能静默结束，难以统一上报 |
| 难测试 / 难维护 | 并发边界不清晰，Review 难追踪 |

> Demo、极短离线计算、第三方 SDK 内部线程可例外；**业务层不要这么写**。

### 按场景优先推荐（从上到下选）

#### 1. 页面内短时异步（最常用）→ **Kotlin 协程 + 生命周期 Scope**

**首选，新项目 Kotlin 业务代码默认用这个。**

| 绑定对象 | Scope | 适用 |
| --- | --- | --- |
| ViewModel | `viewModelScope` | 网络、Repository、跨配置变更（旋转屏）仍需继续的逻辑 |
| Activity / Fragment | `lifecycleScope` | 仅跟当前页面生命周期相关的 UI 副作用 |
| 全局单例（慎用） | `applicationScope` + SupervisorJob | 仅真正跨页面、且与 UI 无关的后台任务 |

**Dispatcher 选用：**

| Dispatcher | 用途 |
| --- | --- |
| `Dispatchers.Main` | 更新 UI（协程内默认切回 Main 后再改 View） |
| `Dispatchers.IO` | 网络、文件、数据库、阻塞 IO |
| `Dispatchers.Default` | CPU 密集：解析、加解密、图片处理、排序 |

**写法要点：**

```kotlin
// ✅ ViewModel 内：页面销毁后 viewModelScope 自动取消
viewModelScope.launch {
    _uiState.value = UiState.Loading
    runCatching {
        withContext(Dispatchers.IO) { repository.fetchHome() }
    }.onSuccess { data ->
        _uiState.value = UiState.Success(data)
    }.onFailure { e ->
        _uiState.value = UiState.Error(e.message)
    }
}

// ✅ Activity 内一次性副作用
lifecycleScope.launch {
    val result = withContext(Dispatchers.IO) { readCache() }
    binding.title.text = result
}
```

- 依赖：`kotlinx-coroutines-android`；ViewModel 用 `lifecycle-viewmodel-ktx`
- **禁止** 在 Activity 里 `GlobalScope.launch`（页面销毁后仍运行）
- 多个步骤用 `async`/`await` 或顺序 `withContext`，不要嵌套裸线程

#### 2. UI 状态驱动 → **ViewModel + StateFlow / LiveData + 协程**

- UI 只观察状态，不在 Activity 里写大段异步逻辑
- 网络结果 → `StateFlow` / `LiveData` → UI `collect` / `observe`
- Loading / Error / Success 统一在 ViewModel 管理

```kotlin
// ✅ UI 层只订阅，不自己开线程
lifecycleScope.launch {
    repeatOnLifecycle(Lifecycle.State.STARTED) {
        viewModel.uiState.collect { state -> render(state) }
    }
}
```

#### 3. 纯 Java 模块、或暂不能上协程 → **ExecutorService / HandlerThread**

| 方式 | 适用 |
| --- | --- |
| `Executors.newFixedThreadPool(n)` | 可复用的后台任务池；**必须**在 Application 或模块级单例管理，禁止每次 `new` 一个池 |
| `HandlerThread` + `Handler` | 需要串行后台队列（如顺序写日志、串行读设备） |
| `Handler(Looper.getMainLooper())` | 子线程完成后 **post 回主线程** 更新 UI |

```java
// ✅ Java：线程池 + 回主线程
executor.execute(() -> {
    String data = loadFromDisk();
    mainHandler.post(() -> textView.setText(data));
});
```

- **禁止** 每次请求 `Executors.newCachedThreadPool()` 或 `new Thread()` 临时起一个
- Activity `onDestroy` 时取消回调、.shutdown 或不再 post 到已销毁 View

#### 4. 可延迟、可重试、需保活的后台任务 → **WorkManager**

**以下场景不要用协程裸跑、更不要 `new Thread()`：**

- 定时同步、离线队列上传
- 失败需指数退避重试
- 进程被杀后仍要执行
- 受系统 Doze / 省电策略约束的任务

```kotlin
// ✅ 上传队列、后台同步
val request = OneTimeWorkRequestBuilder<UploadWorker>()
    .setConstraints(Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build())
    .build()
WorkManager.getInstance(context).enqueue(request)
```

- 需要 **立即** 完成且跟页面强绑定的逻辑 → 仍用 **协程**，不用 WorkManager

#### 5. 持续监听 / 事件流 → **Flow + 协程** 或 **Callback + 主线程 Handler**

- 传感器、下载进度、Socket：用 `callbackFlow` / `channelFlow` 包装，在 `viewModelScope` 里 `collect`
- 老 API 只有 Callback：Callback 里 **不要** 直接改 UI，用 `mainHandler.post { }` 或 `withContext(Main)`

#### 6. 已废弃 / 仅维护老代码时才知道

| API | 状态 |
| --- | --- |
| `AsyncTask` | **已废弃**，禁止新代码使用 |
| `IntentService` | 已废弃，用 **WorkManager** 或 **Foreground Service** |
| 裸 `new Thread()` | 禁止新业务使用 |

### 与 Flutter 混合工程（MethodChannel / Platform View）

- **Dart 侧**异步优先 `async/await`、`Future`、Isolate（重 CPU）；见 Flutter 工程约定
- **Android 原生层**（`android/` 下 Kotlin/Java）：仍遵守本节；Channel 回调若在后台线程，回 Flutter 前按官方 API 要求切线程
- 不要在 Channel 实现里 `new Thread()` 调网络再直接 `result.success` 而不处理 Activity 已销毁

### Code Review 检查清单

- [ ] 是否存在 `new Thread(` / `Thread {` / `.start()` 业务用法
- [ ] 是否存在 `GlobalScope.launch`
- [ ] IO 是否用了 `Dispatchers.IO` 或等价线程池
- [ ] UI 更新是否保证在主线程
- [ ] 页面销毁后异步是否仍会回调 UI
- [ ] 需要重试/保活的任务是否误用协程而应用 WorkManager

### 一句话选型

```
页面内异步     → viewModelScope / lifecycleScope + 协程
UI 状态        → ViewModel + StateFlow/LiveData
Java 老模块    → 共享 ExecutorService + Main Handler
后台同步/上传  → WorkManager
禁止           → new Thread()、AsyncTask、GlobalScope
```

## ML Kit / R8（人脸活体）

- Flutter release 默认 minify。用 `google_mlkit_face_detection` 时，把 `platform/proguard-rules.pro` 拷到 `android/app/proguard-rules.pro`
- 打 release 优先 **AGP 8.11.x**（不要用 9.x：R8 会裁坏 ML Kit，活体 `InputImage` NPE）
- 可选：`android.r8.strictFullModeForKeepRules=false`

## 原生优先

- 权限、设备信息等优先 **Android API + MethodChannel**
- 不为简单逻辑在 Android 层加额外 SDK
