# MicroApp SDK for iOS

小程序容器 SDK，让 iOS 应用集成小程序运行能力。

## 功能特性

- **完整的小程序容器**：提供小程序运行的完整容器环境
- **标准小程序 API**：兼容微信小程序 API，包括 Storage、UI、Navigation、System 等
- **灵活的组件系统**：支持自定义组件和扩展
- **高效的包管理**：小程序包下载、缓存、更新管理
- **完善的存储管理**：以小程序 ID 为命名空间的隔离存储
- **性能追踪**：内置性能追踪和日志系统
- **丰富的示例**：包含 Todo 小程序完整实现

## 系统要求

- iOS 14.0+
- Swift 5.0+
- Xcode 12.0+

## 快速开始

### 安装

#### CocoaPods

```ruby
pod 'MicroAppSDK', '~> 1.0.0'
```

#### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/your-org/microapp-container.git", from: "1.0.0")
]
```

### 初始化

```swift
import MicroAppSDK

// 在 AppDelegate 中初始化 SDK
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    
    MicroAppSDK.initSDK(
        appId: "your-app-id",
        appSecret: "your-app-secret",
        serverUrl: "https://api.example.com",
        debug: true
    )
    
    return true
}
```

### 启动小程序

```swift
// 启动指定小程序
MicroAppSDK.launchApplet(
    appletId: "todo",
    version: nil,  // 不指定则使用最新版本
    query: ["from": "home"],
    scene: 1001
)

// 展示小程序容器
let appletInfo = AppletInfo(id: "todo", name: "Todo小程序")
let containerVC = MicroAppletContainerViewController(appletInfo: appletInfo)
present(containerVC, animated: true)
```

### 关闭小程序

```swift
MicroAppSDK.closeApplet()
```

## API 文档

### MicroAppSDK

#### 类方法

| 方法 | 说明 |
|------|------|
| `initSDK(appId:appSecret:serverUrl:debug:)` | 初始化 SDK |
| `launchApplet(appletId:version:query:scene:)` | 启动小程序 |
| `closeApplet()` | 关闭当前小程序 |
| `preloadApplet(_ appletId:version:)` | 预加载小程序 |
| `clearCache()` | 清除所有缓存 |

#### 属性

| 属性 | 说明 |
|------|------|
| `isInitialized` | SDK 是否已初始化 |
| `currentApplet` | 当前运行的小程序信息 |
| `config` | SDK 配置信息 |

### Storage API

```swift
// 设置存储
try await MicroAppSDK.shared.storage.set("value", forKey: "key"

// 获取存储
let value: String = try await MicroAppSDK.shared.storage.get(forKey: "key")

// 移除存储
try await MicroAppSDK.shared.storage.remove(forKey: "key")

// 清除所有存储
try await MicroAppSDK.shared.storage.clearAll()
```

### Navigation API

```swift
// 导航到页面
runtime.navigateTo(pagePath: "pages/list/list", query: ["id": "123"])

// 返回页面
runtime.navigateBack(delta: 1)

// 重定向到页面
runtime.redirectTo(pagePath: "pages/index/index")

// 切换 Tab 页面
runtime.switchTab(pagePath: "pages/home/home")

// 重新启动
runtime.relaunch(pagePath: "pages/home/home")
```

### UI API

```swift
// 显示 Toast
apiBridge.showToast("操作成功")

// 显示加载框
apiBridge.showLoading("加载中...")

// 隐藏加载框
apiBridge.hideLoading()

// 设置导航栏标题
apiBridge.setNavigationBarTitle("新标题")
```

## 项目结构

```
MicroAppSDK/
├── Sources/
│   ├── Core/                    # 核心模块
│   │   ├── MicroAppSDK.swift    # SDK 入口类
│   │   ├── MicroAppRuntime.swift # 运行时
│   │   └── SDKConfig.swift      # 配置类
│   ├── Engine/                  # 引擎模块
│   │   ├── JSEngine.swift      # JS 引擎
│   │   └── RenderEngine.swift  # 渲染引擎
│   ├── Bridge/                  # 桥接模块
│   │   ├── APIBridge.swift     # API 桥接
│   │   ├── ComponentBridge.swift # 组件桥接
│   │   └── EventBridge.swift   # 事件桥接
│   ├── Manager/                 # 管理器模块
│   │   ├── AppletManager.swift # 小程序管理器
│   │   ├── PackageManager.swift # 包管理器
│   │   └── StorageManager.swift # 存储管理器
│   ├── Models/                  # 数据模型
│   │   ├── AppletInfo.swift
│   │   └── AppletVersion.swift
│   └── Utils/                   # 工具类
│       ├── Logger.swift
│       └── PerformanceTracker.swift
```

## 示例小程序

SDK 包含一个完整的 Todo 小程序示例，包含：

- **待办列表**：添加、完成、删除待办事项
- **数据统计**：查看待办完成情况
- **个人设置**：清除缓存、关于我们

## 错误处理

所有 API 都支持错误处理：

```swift
do {
    try await MicroAppSDK.shared.storage.set("value", forKey: "key")
} catch {
    print("存储失败: \(error.localizedDescription)")
}
```

## 日志配置

```swift
// 启用调试日志
Logger.enabled = true
Logger.logLevel = .debug

// 自定义日志输出
Logger.log("自定义消息", level: .info)
```

## 性能追踪

```swift
// 追踪代码块执行时间
let tracker = PerformanceTracker()
tracker.beginTracking("api_call")
// 执行操作
tracker.endTracking("api_call")

// 获取性能数据
let data = tracker.getData()
```

## 注意事项

1. SDK 需要在主线程初始化
2. 小程序存储以小程序 ID 为命名空间隔离
3. 预加载的小程序会占用内存，请合理使用
4. 调试模式下日志会输出到控制台

## 许可证

MIT License

## 更新日志

### 1.0.0 (2024-01-01)

- 初始版本发布
- 支持小程序启动、运行、关闭
- 实现标准小程序 API
- 提供存储管理和包管理
- 包含 Todo 小程序示例
