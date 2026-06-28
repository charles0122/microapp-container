# MicroApp 多平台 SDK 对比

本文档对比各个平台 SDK 的实现差异和使用方式，帮助开发者快速了解并选择合适的 SDK。

## 平台支持概览

| 平台 | SDK | 语言 | 最低版本 | 状态 |
|------|-----|------|----------|------|
| iOS | [sdk-ios](sdk-ios) | Swift 5.0+ | iOS 14.0+ | ✅ 已完成 |
| Android | [sdk-android](sdk-android) | Kotlin 1.9+ | API 24+ | ✅ 已完成 |
| Flutter | [sdk-flutter](sdk-flutter) | Dart 3.0+ | Flutter 3.10+ | ✅ 已完成 |
| React Native | sdk-react-native | TypeScript | RN 0.70+ | 🔄 待开发 |
| Kotlin Multiplatform | sdk-kmp | Kotlin | Kotlin 1.9+ | 🔄 待开发 |

## 核心 API 对比

### 1. SDK 初始化

#### iOS (Swift)
```swift
import MicroAppSDK

MicroAppSDK.shared.initSDK(
    appId: "your_app_id",
    appSecret: "your_app_secret",
    serverUrl: "https://api.microapp.com",
    debug: true
)
```

#### Android (Kotlin)
```kotlin
import com.microapp.sdk.MicroAppSDK

CoroutineScope(Dispatchers.Main).launch {
    MicroAppSDK.init(
        appId = "your_app_id",
        appSecret = "your_app_secret",
        serverUrl = "https://api.microapp.com",
        debug = true
    )
}
```

#### Flutter (Dart)
```dart
import 'package:microapp_flutter/microapp_flutter.dart';

await MicroAppSDK.init(
    appId: 'your_app_id',
    appSecret: 'your_app_secret',
    serverUrl: 'https://api.microapp.com',
    debug: true,
);
```

### 2. 启动小程序

#### iOS (Swift)
```swift
// 方式一：使用 ViewController
let appletInfo = AppletInfo(id: "todo", name: "Todo小程序")
let containerVC = MicroAppletContainerViewController(appletInfo: appletInfo)
present(containerVC, animated: true)

// 方式二：使用 API
MicroAppSDK.launchApplet(
    appletId: "todo",
    version: nil,
    query: ["from": "home"],
    scene: 1001
)
```

#### Android (Kotlin)
```kotlin
// 方式一：使用 Activity
val intent = MicroAppletContainerActivity.createIntent(
    context = this,
    appletId = "todo",
    query = mapOf("from" to "home")
)
startActivity(intent)

// 方式二：使用 API
CoroutineScope(Dispatchers.Main).launch {
    MicroAppSDK.launchApplet(
        appletId = "todo",
        query = mapOf("from" to "home")
    )
}
```

#### Flutter (Dart)
```dart
// 方式一：使用 Widget
Navigator.push(
    context,
    MaterialPageRoute(
        builder: (context) => const MicroAppletContainer(
            appletId: 'todo_app',
            query: {'from': 'home'},
        ),
    ),
);

// 方式二：使用 API
await MicroAppSDK.launchApplet(
    appletId: 'todo_app',
    query: {'from': 'home'},
);
```

### 3. 关闭小程序

#### iOS (Swift)
```swift
MicroAppSDK.closeApplet()
```

#### Android (Kotlin)
```kotlin
CoroutineScope(Dispatchers.Main).launch {
    MicroAppSDK.closeApplet()
}
```

#### Flutter (Dart)
```dart
await MicroAppSDK.closeApplet()
```

### 4. 存储管理

#### iOS (Swift)
```swift
// 存储数据
try await MicroAppSDK.shared.storage.set("value", forKey: "key")
try await MicroAppSDK.shared.storage.set(42, forKey: "count")
try await MicroAppSDK.shared.storage.set(true, forKey: "enabled")

// 读取数据
let value: String = try await MicroAppSDK.shared.storage.get(forKey: "key")
let count: Int = try await MicroAppSDK.shared.storage.get(forKey: "count")
let enabled: Bool = try await MicroAppSDK.shared.storage.get(forKey: "enabled")

// 移除数据
try await MicroAppSDK.shared.storage.remove(forKey: "key")

// 清除所有数据
try await MicroAppSDK.shared.storage.clearAll()
```

#### Android (Kotlin)
```kotlin
// 存储数据
StorageManager.set(context, appletId, "key", "value")
StorageManager.set(context, appletId, "count", 42)
StorageManager.set(context, appletId, "enabled", true)

// 读取数据
val value: String? = StorageManager.getSync(context, appletId, "key")
val count: Int? = StorageManager.getSync(context, appletId, "count")
val enabled: Boolean? = StorageManager.getSync(context, appletId, "enabled")

// 移除数据
StorageManager.remove(context, appletId, "key")

// 清除所有数据
StorageManager.clear(appletId)
```

#### Flutter (Dart)
```dart
final storage = StorageManager('applet_id');

// 存储数据
await storage.setString('key', 'value');
await storage.setInt('count', 42);
await storage.setBool('enabled', true);

// 读取数据
final value = await storage.getString('key');
final count = await storage.getInt('count');
final enabled = await storage.getBool('enabled');

// 移除数据
await storage.removeItem('key');

// 清除所有数据
await storage.clear();
```

### 5. 小程序商店

#### iOS (Swift)
```swift
let storeVC = AppletStoreViewController()
navigationController?.pushViewController(storeVC, animated: true)
```

#### Android (Kotlin)
```kotlin
startActivity(Intent(this, AppletStoreActivity::class.java))
```

#### Flutter (Dart)
```dart
// 直接使用商店 Widget
Navigator.push(
    context,
    MaterialPageRoute(
        builder: (context) => const AppletStore(),
    ),
);
```

## 小程序容器组件对比

### iOS

- **MicroAppletContainerViewController**: 完整的小程序容器
  - 内置导航栏
  - TabBar 支持（待办、统计、我的）
  - 加载状态、错误处理
  - Todo 小程序完整实现

- **AppletStoreViewController**: 小程序商店
  - 分类浏览
  - 搜索功能
  - 小程序列表

### Android

- **MicroAppletContainerActivity**: 小程序容器 Activity
  - 支持 Fragment 和普通 Activity
  - TabLayout + ViewPager2 实现 TabBar
  - TodoListFragment: 待办列表
  - StatsFragment: 数据统计
  - MineFragment: 个人设置

- **AppletStoreActivity**: 小程序商店
  - RecyclerView 实现列表
  - 搜索功能
  - 分类筛选

### Flutter

- **MicroAppletContainer**: StatefulWidget
  - 完整的 Material Design UI
  - 底部 TabBar 实现
  - TodoListPage: 待办列表
  - StatisticsPage: 数据统计
  - AppProfilePage: 个人设置

- **AppletStore**: 小程序商店 Widget
  - 搜索代理实现
  - GridView 分类展示
  - 热门推荐列表

## 支持的小程序 API

### Storage API

| API | iOS | Android | Flutter |
|-----|-----|---------|---------|
| `wx.setStorage` | ✅ | ✅ | ✅ |
| `wx.getStorage` | ✅ | ✅ | ✅ |
| `wx.removeStorage` | ✅ | ✅ | ✅ |
| `wx.clearStorage` | ✅ | ✅ | ✅ |
| `wx.getStorageInfo` | ✅ | ✅ | ✅ |

### UI API

| API | iOS | Android | Flutter |
|-----|-----|---------|---------|
| `wx.showToast` | ✅ | ✅ | ✅ |
| `wx.showModal` | ✅ | ✅ | ✅ |
| `wx.showLoading` | ✅ | ✅ | ✅ |
| `wx.hideLoading` | ✅ | ✅ | ✅ |
| `wx.setNavigationBarTitle` | ✅ | ✅ | ✅ |

### Navigation API

| API | iOS | Android | Flutter |
|-----|-----|---------|---------|
| `wx.navigateTo` | ✅ | ✅ | ✅ |
| `wx.navigateBack` | ✅ | ✅ | ✅ |
| `wx.redirectTo` | ✅ | ✅ | ✅ |
| `wx.switchTab` | ✅ | ✅ | ✅ |
| `wx.reLaunch` | ✅ | ✅ | ✅ |

### System API

| API | iOS | Android | Flutter |
|-----|-----|---------|---------|
| `wx.getSystemInfo` | ✅ | ✅ | ✅ |
| `wx.getNetworkType` | ✅ | ✅ | ✅ |

### Device API

| API | iOS | Android | Flutter |
|-----|-----|---------|---------|
| `wx.vibrateShort` | ✅ | ✅ | ✅ |
| `wx.vibrateLong` | ✅ | ✅ | ✅ |

### Network API

| API | iOS | Android | Flutter |
|-----|-----|---------|---------|
| `wx.request` | ✅ | ✅ | ✅ |
| `wx.downloadFile` | ✅ | ✅ | ✅ |

## 架构设计对比

### iOS 架构

```
MicroAppSDK/
├── Sources/
│   ├── Core/
│   │   ├── MicroAppSDK.swift         # 单例入口
│   │   ├── MicroAppRuntime.swift     # 运行时管理
│   │   └── SDKConfig.swift           # 配置
│   ├── Engine/
│   │   ├── JSEngine.swift           # JS 引擎接口
│   │   └── RenderEngine.swift        # 渲染引擎接口
│   ├── Bridge/
│   │   ├── APIBridge.swift         # API 实现
│   │   ├── ComponentBridge.swift    # 组件映射
│   │   └── EventBridge.swift        # 事件系统
│   ├── Manager/
│   │   ├── AppletManager.swift      # 小程序管理
│   │   ├── PackageManager.swift      # 包管理
│   │   ├── StorageManager.swift     # 存储管理
│   │   ├── NetworkManager.swift      # 网络管理
│   │   └── DeviceManager.swift       # 设备管理
│   └── Utils/
│       ├── Logger.swift
│       └── PerformanceTracker.swift
└── Sources/
    ├── MicroAppletContainer.swift
    ├── AppletStoreViewController.swift
    └── TodoListViewController.swift
```

### Android 架构

```
sdk-android/
├── microapp-sdk/
│   └── src/main/java/com/microapp/sdk/
│       ├── MicroAppSDK.kt           # 单例入口
│       ├── MicroAppRuntime.kt       # 运行时
│       ├── SDKConfig.kt             # 配置
│       ├── bridge/
│       │   ├── APIBridge.kt       # API 实现
│       │   ├── ComponentBridge.kt  # 组件映射
│       │   └── EventBridge.kt      # 事件系统
│       ├── manager/
│       │   ├── AppletManager.kt    # 小程序管理
│       │   ├── PackageManager.kt    # 包管理
│       │   └── StorageManager.kt   # 存储管理
│       └── util/
│           ├── Logger.kt
│           └── PerformanceTracker.kt
└── src/main/java/com/microapp/
    ├── MicroAppletContainerActivity.kt
    ├── AppletStoreActivity.kt
    └── TodoListFragment.kt
```

### Flutter 架构

```
microapp_flutter/
└── lib/
    ├── microapp_flutter.dart        # SDK 入口
    └── src/
        ├── core/
        │   ├── microapp_sdk.dart   # 单例入口
        │   ├── runtime.dart        # 运行时
        │   └── config.dart         # 配置
        ├── engine/
        │   ├── js_engine.dart      # JS 引擎
        │   └── render_engine.dart  # 渲染引擎
        ├── bridge/
        │   ├── api_bridge.dart     # API 实现
        │   ├── component_bridge.dart # 组件映射
        │   └── event_bridge.dart   # 事件系统
        ├── manager/
        │   ├── applet_manager.dart # 小程序管理
        │   ├── package_manager.dart # 包管理
        │   └── storage_manager.dart # 存储管理
        └── widgets/
            ├── applet_container.dart  # 容器 Widget
            └── applet_store.dart      # 商店 Widget
```

## 数据隔离机制

所有平台都实现了以 `appletId` 为命名空间的数据隔离：

- **iOS**: 使用 `UserDefaults` + `appletId` 前缀
- **Android**: 使用 `SharedPreferences` + `appletId` 前缀
- **Flutter**: 使用 `SharedPreferences` + `appletId` 前缀

## 性能优化

各平台都实现了以下性能优化：

1. **小程序预加载**: 提前加载小程序包到内存
2. **智能缓存**: 缓存小程序包和资源
3. **异步操作**: 使用 async/await 或 Coroutines
4. **性能追踪**: 内置性能监控工具

## 错误处理

各平台都实现了统一的错误处理机制：

- **iOS**: Swift Error 协议
- **Android**: Kotlin Exception
- **Flutter**: Dart Exception

## 选择建议

### 选择 iOS SDK
- 原生 iOS 应用集成
- 需要最佳性能和原生体验
- 使用 Swift 开发

### 选择 Android SDK
- 原生 Android 应用集成
- 使用 Kotlin 或 Java 开发
- 需要 Material Design 风格

### 选择 Flutter SDK
- Flutter 应用集成
- 需要跨平台一致性
- 快速开发多平台应用

## 示例项目

- **iOS**: [sdk-ios/Sources](sdk-ios/Sources)
- **Android**: [sdk-android/demo](sdk-android/demo)
- **Flutter**: [examples/flutter-demo](examples/flutter-demo)

## 下一步

- 查看各平台的详细文档
- 运行示例项目
- 参考示例代码进行开发
- 如有问题，创建 Issue 反馈
