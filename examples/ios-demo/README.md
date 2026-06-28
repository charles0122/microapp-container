# MicroApp iOS SDK 示例应用

这是一个展示如何在 iOS 应用中集成 MicroApp 小程序容器 SDK 的示例项目。

## 功能特性

- 🏠 **首页**：欢迎卡片、快捷入口网格、最近使用、小程序商店入口
- 🛒 **小程序商店**：搜索栏、分类筛选、小程序列表展示
- 👤 **个人中心**：用户信息、设置项、清除缓存
- ✅ **待办清单小程序**：功能完整的 Todo 示例
- 📊 **数据统计**：任务完成情况可视化
- 💾 **本地存储**：小程序数据持久化
- 🌙 **深色模式**：支持深色/浅色模式自动切换

## 环境要求

- Xcode 14.0+
- iOS 14.0+
- Swift 5.0+
- CocoaPods 1.10+

## 快速开始

### 1. 安装依赖

使用 CocoaPods 安装 SDK：

```bash
cd examples/ios-demo
pod install
```

### 2. 打开项目

```bash
open MicroAppDemo.xcworkspace
```

> 注意：请使用 `.xcworkspace` 文件而不是 `.xcodeproj` 文件打开项目。

### 3. 运行应用

在 Xcode 中选择模拟器或真机设备，点击运行按钮即可。

## 项目结构

```
ios-demo/
├── MicroAppDemo/
│   ├── AppDelegate.swift              # 应用入口，初始化 SDK
│   ├── SceneDelegate.swift            # 场景管理
│   ├── ViewController.swift           # 首页
│   ├── HomeTabBarController.swift     # 底部标签栏控制器
│   ├── AppletStoreViewController.swift # 小程序商店页面
│   ├── ProfileViewController.swift    # 个人中心页面
│   ├── Assets.xcassets/               # 资源文件
│   └── Info.plist                     # 应用配置
├── MicroAppDemo.xcodeproj/            # Xcode 项目
├── Podfile                            # CocoaPods 配置
└── README.md                          # 说明文档
```

## SDK 集成步骤

### 方式一：使用 CocoaPods

1. 在项目根目录创建 `Podfile`：

```ruby
platform :ios, '14.0'
use_frameworks!

target 'YourApp' do
  pod 'MicroAppSDK', :path => '../../packages/sdk-ios'
end
```

2. 安装依赖：

```bash
pod install
```

### 方式二：使用 Swift Package Manager

1. 在 Xcode 中选择 File > Add Packages
2. 输入本地 SDK 路径或远程仓库地址
3. 选择 MicroAppSDK 产品

### 1. 初始化 SDK

在 `AppDelegate.swift` 中初始化：

```swift
import UIKit
import MicroAppSDK

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        MicroAppSDK.initSDK(
            appId: "your_app_id",
            appSecret: "your_app_secret",
            serverUrl: "https://your-server.com",
            debug: true
        )
        
        return true
    }
}
```

### 2. 打开小程序

```swift
import MicroAppSDK

// 创建小程序信息
let appletInfo = AppletInfo(
    id: "todo_app",
    name: "待办清单",
    version: "1.0.0"
)

// 创建容器控制器
let containerVC = MicroAppletContainerViewController(appletInfo: appletInfo)
let nav = UINavigationController(rootViewController: containerVC)
nav.modalPresentationStyle = .fullScreen

//  present 打开
present(nav, animated: true)
```

### 3. 预加载小程序（可选）

```swift
// 预加载小程序，提高启动速度
MicroAppSDK.preloadApplet("todo_app", version: "1.0.0")
```

### 4. 清除缓存

```swift
// 清除所有缓存
MicroAppSDK.clearCache()
```

## Todo 小程序功能

示例内置的待办清单小程序包含以下功能：

- ✅ 添加待办事项
- ✅ 标记完成/未完成
- ✅ 删除待办（左滑删除）
- ✅ 优先级设置（高/中/低）
- ✅ 数据持久化存储
- ✅ 完成进度统计
- ✅ 多 Tab 页面（待办/统计/我的）
- ✅ 小程序设置页面

## API 参考

### MicroAppSDK

| 方法 | 说明 |
|------|------|
| `MicroAppSDK.initSDK(appId:appSecret:serverUrl:debug:)` | 初始化 SDK |
| `MicroAppSDK.launchApplet(appletId:version:query:scene:)` | 启动小程序 |
| `MicroAppSDK.closeApplet()` | 关闭当前小程序 |
| `MicroAppSDK.preloadApplet(_:version:)` | 预加载小程序 |
| `MicroAppSDK.clearCache()` | 清除缓存 |
| `MicroAppSDK.currentApplet` | 获取当前小程序 |
| `MicroAppSDK.isInitialized` | SDK 是否已初始化 |

### MicroAppletContainerViewController

| 方法 | 说明 |
|------|------|
| `init(appletInfo:)` | 使用小程序信息初始化 |
| `init(appletId:)` | 使用小程序 ID 初始化 |
| `closeApplet()` | 关闭小程序 |

### AppletInfo

| 属性 | 类型 | 说明 |
|------|------|------|
| `id` | String | 小程序 ID |
| `name` | String | 小程序名称 |
| `version` | String | 当前版本 |
| `icon` | String? | 小程序图标 |
| `description` | String? | 小程序描述 |
| `isDownloaded` | Bool | 是否已下载 |

## 配置选项

### SDKConfig

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| appId | String | - | 应用 ID |
| appSecret | String | - | 应用密钥 |
| serverUrl | String | - | 服务端地址 |
| debug | Bool | false | 是否开启调试模式 |
| logLevel | LogLevel | .warning | 日志级别 |
| cacheSizeLimit | Int | 100MB | 缓存大小限制 |
| requestTimeout | TimeInterval | 30s | 网络请求超时时间 |
| enablePerformanceTracking | Bool | true | 是否启用性能追踪 |

## 深色模式支持

本项目完全支持深色模式，使用系统提供的动态颜色：

- `.systemBackground` / `.secondarySystemBackground`
- `.label` / `.secondaryLabel` / `.tertiaryLabel`
- `.systemGroupedBackground` / `.secondarySystemGroupedBackground`

## 常见问题

### Q: 如何更换 AppID 和 AppSecret？

在 `AppDelegate.swift` 中修改以下代码：

```swift
MicroAppSDK.initSDK(
    appId: "your_app_id",
    appSecret: "your_app_secret",
    serverUrl: "https://your-server.com",
    debug: true
)
```

### Q: 如何添加更多小程序？

在 `AppletStoreViewController.swift` 的 `recommendedApplets` 数组中添加新的小程序配置。

### Q: 如何自定义小程序容器外观？

继承 `MicroAppletContainerViewController` 并重写相关方法，或使用 UIAppearance 协议自定义导航栏和 TabBar 样式。

### Q: 运行时报错 "No such module 'MicroAppSDK'"

请确保：
1. 已执行 `pod install`
2. 使用 `.xcworkspace` 文件打开项目
3. Podfile 中的路径正确指向 SDK 位置

## 更多信息

- [iOS SDK 文档](../../packages/sdk-ios/README.md)
- [项目 README](../../README.md)
- [SDK 集成指南](../../docs/sdk-integration-guide.md)

## License

MIT License
