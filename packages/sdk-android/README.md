# MicroApp Android SDK

小程序容器 SDK，为 Android 应用提供小程序运行能力。

## 功能特性

- **小程序运行容器**: 提供完整的小程序运行环境
- **JS 引擎**: 内置 JavaScript 引擎，支持小程序逻辑执行
- **渲染引擎**: 高效的视图渲染引擎
- **API 桥接**: 完整的小程序 API 实现
- **存储管理**: 以小程序为命名空间的持久化存储
- **包管理**: 小程序包下载、更新、缓存管理
- **性能追踪**: 内置性能监控工具

## 项目结构

```
sdk-android/
├── microapp-sdk/               # SDK 核心模块
│   ├── build.gradle
│   └── src/main/
│       ├── java/com/microapp/sdk/
│       │   ├── MicroAppSDK.kt       # SDK 入口
│       │   ├── MicroAppRuntime.kt   # 运行时
│       │   ├── SDKConfig.kt         # 配置
│       │   ├── engine/              # 引擎模块
│       │   ├── bridge/              # 桥接模块
│       │   ├── manager/             # 管理器模块
│       │   ├── model/               # 数据模型
│       │   └── util/                # 工具类
│       └── AndroidManifest.xml
├── src/                          # 容器和示例
│   └── java/com/microapp/
│       ├── MicroAppletContainerActivity.kt
│       ├── AppletStoreActivity.kt
│       └── TodoListFragment.kt
└── demo/                          # Demo 应用
    └── src/main/
```

## 快速开始

### 1. 添加依赖

在 `settings.gradle` 中包含 SDK 模块：

```groovy
include ':microapp-sdk'
```

在 `build.gradle` 中添加依赖：

```groovy
dependencies {
    implementation project(':microapp-sdk')
}
```

### 2. 初始化 SDK

在 Application 中初始化：

```kotlin
class DemoApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        StorageManager.setContext(this)

        CoroutineScope(Dispatchers.Main).launch {
            MicroAppSDK.init(
                appId = "your_app_id",
                appSecret = "your_app_secret",
                serverUrl = "https://api.microapp.com",
                debug = true
            )
        }
    }
}
```

### 3. 启动小程序

```kotlin
// 启动 Todo 小程序
val intent = MicroAppletContainerActivity.createIntent(
    context = this,
    appletId = "todo",
    version = "1.0.0",
    query = mapOf("from" to "home")
)
startActivity(intent)
```

### 4. 打开小程序商店

```kotlin
startActivity(Intent(this, AppletStoreActivity::class.java))
```

## API 文档

### MicroAppSDK

SDK 单例，提供所有小程序相关功能。

#### 初始化

```kotlin
suspend fun init(
    appId: String,
    appSecret: String,
    serverUrl: String,
    debug: Boolean = false
)
```

#### 启动小程序

```kotlin
suspend fun launchApplet(
    appletId: String,
    version: String? = null,
    query: Map<String, String>? = null,
    scene: Int? = null
)
```

#### 关闭小程序

```kotlin
suspend fun closeApplet()
```

#### 预加载小程序

```kotlin
suspend fun preloadApplet(appletId: String, version: String? = null)
```

#### 清除缓存

```kotlin
suspend fun clearCache()
```

#### 属性

- `currentApplet: AppletInfo?` - 当前运行的小程序信息
- `isInitialized: Boolean` - SDK 是否已初始化

### StorageManager

存储管理器，提供以小程序为命名空间的持久化存储。

```kotlin
// 存储数据
StorageManager.set(context, appletId, "key", "value")
StorageManager.set(context, appletId, "count", 42)

// 读取数据
val value: String? = StorageManager.getSync(context, appletId, "key")
val count: Int? = StorageManager.getSync(context, appletId, "count")

// 清除数据
StorageManager.clear(appletId)
```

支持的类型：`Int`, `Long`, `Float`, `Boolean`, `String`, `Set<String>`, `ByteArray`

### APIBridge

小程序 API 桥接，实现标准小程序 API：

#### Storage API

- `wx.setStorage`
- `wx.getStorage`
- `wx.removeStorage`
- `wx.clearStorage`
- `wx.getStorageInfo`

#### UI API

- `wx.showToast`
- `wx.showModal`
- `wx.showLoading`
- `wx.hideLoading`
- `wx.setNavigationBarTitle`

#### Navigation API

- `wx.navigateTo`
- `wx.navigateBack`
- `wx.redirectTo`
- `wx.switchTab`
- `wx.reLaunch`

#### System API

- `wx.getSystemInfo`
- `wx.getNetworkType`

#### Device API

- `wx.vibrateShort`
- `wx.vibrateLong`

#### Network API

- `wx.request`
- `wx.downloadFile`

## 小程序开发

### Todo 小程序

内置的 Todo 小程序示例，包含：

- **待办列表**: 添加、完成、删除待办事项
- **数据统计**: 查看待办完成情况
- **个人设置**: 清除数据、关于

### 创建自定义小程序

1. 在 `AppletManager` 中注册小程序信息
2. 实现小程序主脚本逻辑
3. 在小程序商店中展示

## 技术规范

- **Kotlin**: 1.9+
- **Android Gradle Plugin**: 8.0+
- **支持版本**: Android API 24+ (Android 7.0)
- **异步编程**: Kotlin Coroutines
- **视图绑定**: ViewBinding

## 性能优化

- 小程序包预加载
- 智能缓存管理
- 异步存储操作
- 性能追踪工具

## 错误处理

SDK 提供完整的错误处理机制：

```kotlin
try {
    MicroAppSDK.launchApplet("invalid_id")
} catch (e: Exception) {
    // 处理错误
    Logger.e("Error", "Launch failed", e)
}
```

## 调试

开启调试模式获取详细日志：

```kotlin
MicroAppSDK.init(
    appId = "your_app_id",
    appSecret = "your_app_secret",
    serverUrl = "https://api.microapp.com",
    debug = true  // 开启调试
)
```

## 许可证

MIT License

## 版本历史

### v1.0.0

- 初始版本
- 小程序容器功能
- Todo 示例小程序
- 小程序商店
- 完整 API 实现
