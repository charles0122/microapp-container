# MicroApp KMP SDK

基于 Kotlin Multiplatform (KMP) 技术的小程序容器 SDK，支持 Android、iOS、JVM 和 Web 平台。

## 特性

- **跨平台**: 一次编写，编译到 Android、iOS、JVM 和 Web
- **原生性能**: 各平台使用原生 API 和实现
- **模块化架构**: 清晰的模块划分，便于扩展
- **存储抽象**: 各平台使用原生存储机制
- **日志系统**: 统一的日志接口
- **API Bridge**: 统一的 API 调用接口

## 平台支持

| 平台 | 状态 | 存储实现 | 日志输出 |
|------|------|----------|----------|
| Android | ✅ | SharedPreferences | Logcat |
| iOS | ✅ | NSUserDefaults | NSLog |
| JVM | ✅ | java.util.prefs.Preferences | Console |
| Web (JS) | ✅ | localStorage | console |

## 项目结构

```
sdk-kmp/
├── microapp-sdk/              # SDK 核心模块
│   ├── src/
│   │   ├── commonMain/       # 公共代码
│   │   ├── androidMain/       # Android 特定实现
│   │   ├── iosMain/          # iOS 特定实现
│   │   ├── jvmMain/          # JVM 特定实现
│   │   └── jsMain/           # JavaScript 特定实现
│   └── build.gradle.kts
├── demo/                      # Demo 应用
│   ├── src/
│   └── build.gradle.kts
├── settings.gradle.kts
├── build.gradle.kts
└── gradle.properties
```

## 快速开始

### 1. 初始化 SDK

```kotlin
CoroutineScope(Dispatchers.Main).launch {
    MicroAppSDK.init(
        MicroAppConfig(
            appId = "your_app_id",
            appSecret = "your_app_secret",
            serverUrl = "https://api.microapp.com",
            debug = true
        )
    )
}
```

### 2. 启动小程序

```kotlin
CoroutineScope(Dispatchers.Main).launch {
    val applet = MicroAppSDK.launchApplet(
        "todo_app",
        LaunchOptions(
            version = "1.0.0",
            query = mapOf("from" to "home")
        )
    )
    println("Opened: ${applet.name}")
}
```

### 3. 关闭小程序

```kotlin
CoroutineScope(Dispatchers.Main).launch {
    MicroAppSDK.closeApplet()
}
```

### 4. 存储操作

```kotlin
val storage = StorageManager("todo_app")

// 保存数据
storage.setString("user_name", "张三")
storage.setInt("age", 25)
storage.setBoolean("is_vip", true)

// 读取数据
val name = storage.getString("user_name")
val age = storage.getInt("age")
val isVip = storage.getBoolean("is_vip")

// 删除数据
storage.remove("age")

// 清空所有数据
storage.clear()
```

### 5. 日志

```kotlin
val logger = Logger("MyTag")

logger.debug("Debug message")
logger.info("Info message")
logger.warn("Warning message")
logger.error("Error message", throwable)
```

## API 参考

### MicroAppSDK

| 方法 | 描述 |
|------|------|
| `init(config)` | 初始化 SDK |
| `launchApplet(id, options?)` | 启动小程序 |
| `closeApplet()` | 关闭当前小程序 |
| `preloadApplet(id)` | 预加载小程序 |
| `clearCache()` | 清空缓存 |
| `getCurrentApplet()` | 获取当前小程序信息 |
| `isInitialized()` | 检查是否已初始化 |

### StorageManager

| 方法 | 描述 |
|------|------|
| `setString(key, value)` | 保存字符串 |
| `getString(key)` | 获取字符串 |
| `setInt(key, value)` | 保存整数 |
| `getInt(key)` | 获取整数 |
| `setBoolean(key, value)` | 保存布尔值 |
| `getBoolean(key)` | 获取布尔值 |
| `setLong(key, value)` | 保存长整数 |
| `getLong(key)` | 获取长整数 |
| `setDouble(key, value)` | 保存双精度浮点数 |
| `getDouble(key)` | 获取双精度浮点数 |
| `remove(key)` | 删除指定键 |
| `clear()` | 清空所有数据 |
| `getAllKeys()` | 获取所有键 |

### API Bridge

SDK 提供了统一的 API Bridge 接口：

- **StorageAPI**: 存储操作
- **UIAPI**: UI 操作（Toast、Modal、Loading）
- **NavigationAPI**: 导航操作
- **SystemAPI**: 系统信息
- **NetworkAPI**: 网络请求

## Gradle 配置

### Root build.gradle.kts

```kotlin
plugins {
    kotlin("multiplatform") version "1.9.20" apply false
    id("com.android.library") version "8.2.0" apply false
    id("org.jetbrains.kotlin.native.cocoapods") version "1.9.20" apply false
}
```

### Module build.gradle.kts

```kotlin
plugins {
    kotlin("multiplatform")
    id("com.android.library")
    id("org.jetbrains.kotlin.native.cocoapods")
}

kotlin {
    android()
    ios()
    jvm()
    js(IR) { browser() }
}

android {
    namespace = "com.microapp.sdk"
    compileSdk = 34
}
```

## 构建

### Android

```bash
./gradlew :microapp-sdk:build
```

### iOS

```bash
./gradlew :microapp-sdk:linkDebugFrameworkIosArm64
```

### JVM

```bash
./gradlew :microapp-sdk:build
```

### Web

```bash
./gradlew :microapp-sdk:jsBrowserProductionWebpack
```

## Demo 应用

Demo 模块包含：

- **Android**: MainActivity 演示 SDK 初始化和小程序启动
- **iOS**: IosApp 演示 SDK 初始化
- **Desktop**: DesktopApp 演示 JVM 平台使用

## 最佳实践

1. **初始化**: 应用启动时尽早初始化 SDK
2. **错误处理**: 使用 try-catch 捕获异步操作异常
3. **存储**: 敏感数据使用加密存储
4. **日志**: 生产环境关闭 debug 日志
5. **预加载**: 提前预加载常用小程序提升体验

## License

MIT License
