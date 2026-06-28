# MicroApp Android Demo

这是一个展示如何集成 MicroApp Android SDK 并运行 Todo 小程序的示例项目。

## 项目介绍

本项目是 MicroApp 小程序平台的 Android 客户端示例，演示了如何在 Android 应用中集成 MicroApp SDK，并通过示例界面展示小程序的启动、管理等功能。

### 主要功能

- **首页**：欢迎卡片、快捷入口、最近使用的小程序、小程序商店入口
- **小程序商店**：小程序分类浏览、搜索、小程序列表展示
- **我的**：用户信息展示、清除缓存、关于我们、意见反馈

## 环境要求

| 项目 | 版本 |
|------|------|
| Android Studio | Hedgehog (2023.1.1) 及以上 |
| Kotlin | 1.9.0+ |
| Android Gradle Plugin | 8.2.0+ |
| Gradle | 8.0+ |
| 最低 SDK | 24 (Android 7.0) |
| 目标 SDK | 34 |
| JDK | 17 |

## 项目结构

```
android-demo/
├── app/
│   ├── build.gradle                    # 应用模块构建配置
│   ├── proguard-rules.pro              # 混淆规则
│   └── src/main/
│       ├── AndroidManifest.xml         # 应用清单文件
│       ├── java/com/microapp/demo/
│       │   ├── DemoApplication.kt      # Application 类，SDK 初始化
│       │   ├── MainActivity.kt         # 主 Activity，底部导航
│       │   ├── ui/
│       │   │   ├── home/
│       │   │   │   ├── HomeFragment.kt       # 首页 Fragment
│       │   │   │   ├── QuickEntryAdapter.kt  # 快捷入口适配器
│       │   │   │   └── RecentAppletAdapter.kt # 最近使用适配器
│       │   │   ├── store/
│       │   │   │   ├── StoreFragment.kt      # 小程序商店 Fragment
│       │   │   │   ├── CategoryAdapter.kt    # 分类适配器
│       │   │   │   └── AppletAdapter.kt      # 小程序列表适配器
│       │   │   └── profile/
│       │   │       └── ProfileFragment.kt    # 我的页面 Fragment
│       │   └── adapter/
│       │       └── ViewPagerAdapter.kt       # ViewPager 适配器
│       └── res/
│           ├── layout/                 # 布局文件
│           ├── drawable/               # 图标和图形资源
│           ├── values/                 # 字符串、颜色、主题
│           ├── menu/                   # 菜单资源
│           └── mipmap-*/               # 启动器图标
├── build.gradle                        # 项目级构建配置
├── settings.gradle                     # 项目设置
├── gradle.properties                   # Gradle 属性
└── README.md                           # 项目说明文档
```

## 运行步骤

### 1. 准备工作

确保你已经：
- 安装了 Android Studio Hedgehog (2023.1.1) 或更高版本
- 配置了 Android SDK
- 拥有 MicroApp SDK 的源码（位于 `../../packages/sdk-android/microapp-sdk`）

### 2. 克隆项目

```bash
# 确保项目结构正确
# 项目根目录
# ├── packages/
# │   └── sdk-android/
# │       └── microapp-sdk/
# └── examples/
#     └── android-demo/  (当前目录)
```

### 3. 使用 Android Studio 打开

1. 启动 Android Studio
2. 选择 `File` -> `Open`
3. 选择 `examples/android-demo` 目录
4. 等待 Gradle 同步完成

### 4. 配置 SDK 参数

在 `DemoApplication.kt` 中修改配置参数：

```kotlin
private const val APP_ID = "your_app_id"
private const val APP_SECRET = "your_app_secret"
private const val SERVER_URL = "https://your-api-server.com"
```

### 5. 运行项目

1. 连接 Android 设备或启动模拟器
2. 点击工具栏中的 `Run` 按钮
3. 选择目标设备并运行

## 功能截图说明

### 首页
- 顶部渐变欢迎卡片，展示欢迎语
- 快捷入口区域，横向滚动，包含待办清单、天气预报、计算器、便签笔记
- 最近使用的小程序列表
- 小程序商店入口卡片

### 小程序商店
- 顶部搜索栏，支持搜索小程序
- 分类横向滚动标签（全部、工具、生活、娱乐、社交等）
- 小程序列表展示，点击可打开小程序

### 我的页面
- 用户信息卡片（渐变背景）
- 设置列表：清除缓存、关于我们、意见反馈
- 显示缓存大小和版本号

## SDK 集成步骤

### 1. 在 settings.gradle 中添加 SDK 模块

```groovy
include ':microapp-sdk'
project(':microapp-sdk').projectDir = file('../../packages/sdk-android/microapp-sdk')
```

### 2. 在 app/build.gradle 中添加依赖

```groovy
dependencies {
    implementation project(':microapp-sdk')
}
```

### 3. 在 AndroidManifest.xml 中添加权限

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

### 4. 初始化 SDK

在 `Application.onCreate()` 中初始化：

```kotlin
class DemoApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        
        val config = MicroAppConfig.Builder()
            .appId("your_app_id")
            .appSecret("your_app_secret")
            .serverUrl("https://your-server.com")
            .debug(true)
            .build()
        
        MicroAppSDK.init(this, config)
        StorageManager.init(this)
    }
}
```

### 5. 打开小程序

```kotlin
val intent = MicroAppletContainerActivity.createIntent(
    context = requireContext(),
    appletId = "todo_app"
)
startActivity(intent)
```

## 技术栈

- **语言**：Kotlin
- **UI 框架**：Material Design 3
- **视图绑定**：ViewBinding
- **异步处理**：Kotlin Coroutines
- **UI 组件**：
  - ViewPager2 + FragmentStateAdapter
  - RecyclerView + CardView
  - ConstraintLayout
  - BottomNavigationView
  - MaterialToolbar

## 常见问题

### 1. Gradle 同步失败

**问题**：找不到 microapp-sdk 模块

**解决方案**：
- 确保 `../../packages/sdk-android/microapp-sdk` 路径存在
- 检查 `settings.gradle` 中的路径配置是否正确
- 如路径不同，请修改为实际的 SDK 路径

### 2. 编译失败，提示找不到符号

**问题**：MicroAppSDK 相关类找不到

**解决方案**：
- 确保 SDK 模块已正确添加到项目中
- 执行 `Build` -> `Clean Project` 然后 `Rebuild Project`
- 检查 SDK 版本是否与 Demo 兼容

### 3. 小程序无法打开

**问题**：点击小程序后提示加载失败

**解决方案**：
- 检查网络连接是否正常
- 确认 APP_ID 和 APP_SECRET 配置正确
- 确认小程序 ID 存在于服务器上
- 查看 Logcat 中的错误日志

### 4. 运行时崩溃

**问题**：应用启动后立即崩溃

**解决方案**：
- 检查是否已在 `AndroidManifest.xml` 中配置 `DemoApplication`
- 检查 SDK 初始化参数是否正确
- 查看 Logcat 中的堆栈信息

## 相关文档

- [MicroApp SDK 文档](../../docs/)
- [MicroApp 小程序开发指南](../../docs/guide/)
- [API 参考](../../docs/api/)

## License

MIT License
