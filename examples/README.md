# MicroApp 示例项目

本目录包含各个平台的示例应用，展示如何集成 MicroApp 小程序容器 SDK 并运行 Todo 小程序。

## 📱 示例项目列表

| 平台 | 目录 | 状态 | 文档 |
|------|------|------|------|
| Flutter | [flutter-demo](flutter-demo) | ✅ 完成 | [README](flutter-demo/README.md) |
| iOS | [ios-demo](ios-demo) | ✅ 完成 | [README](ios-demo/README.md) |
| Android | [android-demo](android-demo) | ✅ 完成 | [README](android-demo/README.md) |

## 🎯 每个示例项目包含

### 1. 宿主应用
- 首页（快捷入口、最近使用、推荐）
- 小程序商店（搜索、分类、列表）
- 个人中心（设置、缓存管理）

### 2. Todo 小程序
每个示例都集成了功能完整的 Todo 小程序，包含：
- ✅ **待办列表**: 添加、完成、删除、筛选
- 📊 **数据统计**: 完成率、总任务数、进度可视化
- ⚙️ **个人设置**: 数据管理、清除缓存、版本信息
- 💾 **数据持久化**: 各平台原生存储 + appletId 命名空间隔离

## 🚀 快速开始

### Flutter 示例

```bash
cd flutter-demo
flutter pub get
flutter run
```

**环境要求**: Flutter SDK >= 3.10.0

### iOS 示例

```bash
cd ios-demo
pod install
open MicroAppDemo.xcworkspace
# 在 Xcode 中点击运行
```

**环境要求**: 
- Xcode 14.0+
- iOS 14.0+
- CocoaPods

### Android 示例

```bash
# 使用 Android Studio 打开 android-demo 目录
# 或使用命令行
cd android-demo
./gradlew assembleDebug
adb install app/build/outputs/apk/debug/app-debug.apk
```

**环境要求**:
- Android Studio Hedgehog+
- Android SDK API 24+
- JDK 17

## 📖 各平台示例详情

### Flutter 示例

**路径**: [flutter-demo](flutter-demo)

**技术栈**:
- Flutter 3.10+
- Dart 3.0+
- Material Design 3

**项目结构**:
```
lib/
├── main.dart                    # 应用入口，初始化 SDK
└── pages/
    ├── home_page.dart           # 首页（快捷入口、最近使用）
    ├── applet_store_page.dart   # 小程序商店
    └── profile_page.dart        # 个人中心
```

**核心代码**:
- 初始化 SDK: [main.dart](flutter-demo/lib/main.dart)
- 打开小程序: [home_page.dart](flutter-demo/lib/pages/home_page.dart)
- 小程序容器: 来自 `package:microapp_flutter`

---

### iOS 示例

**路径**: [ios-demo](ios-demo)

**技术栈**:
- Swift 5.0+
- UIKit（纯代码布局）
- iOS 14.0+

**项目结构**:
```
MicroAppDemo/
├── AppDelegate.swift             # SDK 初始化
├── SceneDelegate.swift           # 场景管理
├── HomeTabBarController.swift    # 底部 TabBar
├── ViewController.swift          # 首页
├── AppletStoreViewController.swift # 小程序商店
└── ProfileViewController.swift   # 个人中心
```

**核心代码**:
- 初始化 SDK: [AppDelegate.swift](ios-demo/MicroAppDemo/AppDelegate.swift)
- 打开小程序: [ViewController.swift](ios-demo/MicroAppDemo/ViewController.swift)
- 小程序容器: 来自 `MicroAppSDK`

---

### Android 示例

**路径**: [android-demo](android-demo)

**技术栈**:
- Kotlin 1.9+
- Material Design 3
- ViewBinding
- ViewPager2 + Fragment

**项目结构**:
```
app/src/main/java/com/microapp/demo/
├── DemoApplication.kt            # SDK 初始化
├── MainActivity.kt               # 主 Activity + 底部导航
├── adapter/
│   └── ViewPagerAdapter.kt       # ViewPager 适配器
└── ui/
    ├── home/
    │   ├── HomeFragment.kt       # 首页
    │   ├── QuickEntryAdapter.kt  # 快捷入口
    │   └── RecentAppletAdapter.kt # 最近使用
    ├── store/
    │   ├── StoreFragment.kt      # 小程序商店
    │   ├── CategoryAdapter.kt    # 分类适配器
    │   └── AppletAdapter.kt      # 小程序列表
    └── profile/
        └── ProfileFragment.kt    # 我的页面
```

**核心代码**:
- 初始化 SDK: [DemoApplication.kt](android-demo/app/src/main/java/com/microapp/demo/DemoApplication.kt)
- 打开小程序: [HomeFragment.kt](android-demo/app/src/main/java/com/microapp/demo/ui/home/HomeFragment.kt)
- 小程序容器: 来自 `com.microapp.sdk`

---

## 🔧 集成步骤（通用）

所有平台的集成都遵循类似的步骤：

### 1. 添加 SDK 依赖

**Flutter**:
```yaml
dependencies:
  microapp_flutter: ^1.0.0
```

**iOS**:
```ruby
pod 'MicroAppSDK', '~> 1.0.0'
```

**Android**:
```gradle
implementation 'com.microapp:sdk:1.0.0'
```

### 2. 初始化 SDK

在应用启动时初始化：

**Flutter**:
```dart
await MicroAppSDK.init(
  appId: 'your_app_id',
  appSecret: 'your_app_secret',
  serverUrl: 'https://your-server.com',
);
```

**iOS**:
```swift
MicroAppSDK.shared.initSDK(
    appId: "your_app_id",
    appSecret: "your_app_secret",
    serverUrl: "https://your-server.com"
)
```

**Android**:
```kotlin
MicroAppSDK.init(
    appId = "your_app_id",
    appSecret = "your_app_secret",
    serverUrl = "https://your-server.com"
)
```

### 3. 打开小程序

**Flutter**:
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const MicroAppletContainer(
      appletId: 'todo_app',
    ),
  ),
);
```

**iOS**:
```swift
let appletInfo = AppletInfo(id: "todo_app", name: "待办清单")
let containerVC = MicroAppletContainerViewController(appletInfo: appletInfo)
present(containerVC, animated: true)
```

**Android**:
```kotlin
val intent = MicroAppletContainerActivity.createIntent(
    context = this,
    appletId = "todo_app"
)
startActivity(intent)
```

## 🎨 Todo 小程序功能对比

| 功能 | Flutter | iOS | Android |
|------|---------|-----|---------|
| 添加待办 | ✅ | ✅ | ✅ |
| 标记完成 | ✅ | ✅ | ✅ |
| 删除待办 | ✅（左滑） | ✅（左滑） | ✅（对话框） |
| 优先级设置 | ✅ | ✅ | ⚠️ 部分 |
| 完成率统计 | ✅ | ✅ | ✅ |
| 统计图表 | ✅ | ✅ | ✅ |
| 数据持久化 | ✅ | ✅ | ✅ |
| 个人设置页 | ✅ | ✅ | ✅ |
| 深色模式 | ✅ | ✅ | ✅ |

## 📚 相关文档

- [快速开始指南](../docs/getting-started.md)
- [SDK 接入指南](../docs/sdk-integration-guide.md)
- [多平台 SDK 对比](../docs/sdk-comparison.md)
- [Flutter SDK 文档](../packages/sdk-flutter/README.md)
- [iOS SDK 文档](../packages/sdk-ios/README.md)
- [Android SDK 文档](../packages/sdk-android/README.md)

## 🐛 常见问题

### Q: 示例项目无法运行？

请确保：
1. 已正确安装对应平台的开发环境
2. SDK 路径配置正确（本地路径引用）
3. 依赖已正确安装（flutter pub get / pod install / gradle sync）

### Q: 如何修改示例的 appId 等配置？

- **Flutter**: 修改 `lib/main.dart`
- **iOS**: 修改 `AppDelegate.swift`
- **Android**: 修改 `DemoApplication.kt`

### Q: 如何添加自己的小程序？

1. 将小程序包放到对应位置
2. 在商店列表中添加小程序信息
3. 点击后通过 `MicroAppSDK.launchApplet()` 启动

## 🤝 贡献

欢迎提交 PR 改进示例项目，或添加新的示例！

## 📄 许可证

所有示例项目均采用 MIT 许可证。
