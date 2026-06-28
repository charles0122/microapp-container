# MicroApp Flutter SDK

Flutter 版本的 MicroApp Container SDK，让 Flutter 应用能够集成小程序运行能力，快速构建超级应用。

## 功能特性

- 🚀 轻量级小程序运行时，秒级启动
- 📱 原生渲染性能，流畅体验
- 🔌 插件化架构，易于扩展
- 🔐 安全沙箱隔离，数据安全
- 📦 小程序热更新，版本管理
- 🌐 兼容主流小程序标准
- 💾 本地数据存储，离线可用
- 📊 性能监控和日志系统

## 快速开始

### 添加依赖

在项目的 `pubspec.yaml` 中添加：

```yaml
dependencies:
  flutter:
    sdk: flutter
  microapp_flutter: ^1.0.0
```

或者从本地路径引入（开发阶段）：

```yaml
dependencies:
  microapp_flutter:
    path: ../packages/sdk-flutter
```

### 初始化 SDK

在应用启动时初始化 SDK：

```dart
import 'package:microapp_flutter/microapp_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MicroAppSDK.init(
    appId: 'your_app_id',
    appSecret: 'your_app_secret',
    serverUrl: 'https://your-server.com',
    debug: kDebugMode,
    logLevel: kDebugMode ? LogLevel.debug : LogLevel.info,
    maxConcurrentApplets: 5,
  );

  runApp(const MyApp());
}
```

## 使用方式

### 1. 使用小程序容器 Widget

```dart
import 'package:microapp_flutter/microapp_flutter.dart';

// 打开小程序
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const MicroAppletContainer(
      appletId: 'todo_app',
      initialPage: 'index',
      query: {'from': 'home', 'source': 'demo'},
    ),
    fullscreenDialog: true,
  ),
);
```

### 2. 使用 API 方式启动

```dart
// 启动小程序
await MicroAppSDK.launchApplet(
  appletId: 'todo_app',
  version: '1.0.0',
  query: {'from': 'home'},
  scene: 1001,
  initialPage: 'index',
);

// 关闭小程序
await MicroAppSDK.closeApplet();

// 预加载小程序
await MicroAppSDK.preloadApplet('todo_app');

// 清除缓存
await MicroAppSDK.clearCache();
```

### 3. 使用小程序商店组件

```dart
import 'package:microapp_flutter/microapp_flutter.dart';

class AppletStorePage extends StatelessWidget {
  const AppletStorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppletStore();
  }
}
```

## API 参考

### MicroAppSDK

| 方法/属性 | 类型 | 说明 |
|----------|------|------|
| `MicroAppSDK.init()` | `Future<void>` | 初始化 SDK |
| `MicroAppSDK.launchApplet()` | `Future<void>` | 启动小程序 |
| `MicroAppSDK.closeApplet()` | `Future<void>` | 关闭当前小程序 |
| `MicroAppSDK.preloadApplet()` | `Future<void>` | 预加载小程序 |
| `MicroAppSDK.clearCache()` | `Future<void>` | 清除所有缓存 |
| `MicroAppSDK.currentApplet` | `AppletInfo?` | 获取当前小程序 |
| `MicroAppSDK.isInitialized` | `bool` | SDK 是否已初始化 |
| `MicroAppSDK.runtime` | `MicroAppRuntime` | 获取运行时实例 |
| `MicroAppSDK.config` | `SDKConfig?` | 获取配置 |

### MicroAppletContainer

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| appletId | String | 是 | 小程序 ID |
| initialPage | String? | 否 | 初始页面路径 |
| query | Map\<String, String\>? | 否 | 启动参数 |

### AppletStore

小程序商店组件，包含：
- 小程序搜索
- 分类浏览
- 热门推荐
- 最近使用
- 小程序详情

## 支持的小程序 API

### 网络 API

| API | 说明 |
|-----|------|
| `wx.request` | 发起网络请求 |
| `wx.downloadFile` | 下载文件 |

### 存储 API

| API | 说明 |
|-----|------|
| `wx.setStorage` | 存储数据 |
| `wx.getStorage` | 获取数据 |
| `wx.removeStorage` | 删除数据 |
| `wx.clearStorage` | 清空存储 |
| `wx.getStorageInfo` | 获取存储信息 |

### 界面 API

| API | 说明 |
|-----|------|
| `wx.showToast` | 显示提示框 |
| `wx.showModal` | 显示模态对话框 |
| `wx.showLoading` | 显示加载中 |
| `wx.hideLoading` | 隐藏加载中 |
| `wx.setNavigationBarTitle` | 设置导航栏标题 |

### 导航 API

| API | 说明 |
|-----|------|
| `wx.navigateTo` | 跳转到新页面 |
| `wx.navigateBack` | 返回上一页 |
| `wx.redirectTo` | 重定向到页面 |
| `wx.switchTab` | 切换 Tab |
| `wx.reLaunch` | 重新启动 |

### 系统 API

| API | 说明 |
|-----|------|
| `wx.getSystemInfo` | 获取系统信息 |
| `wx.getNetworkType` | 获取网络类型 |

### 设备 API

| API | 说明 |
|-----|------|
| `wx.vibrateShort` | 短震动 |
| `wx.vibrateLong` | 长震动 |

## 支持的组件

| 组件 | 说明 |
|------|------|
| view | 视图容器 |
| text | 文本 |
| image | 图片 |
| button | 按钮 |
| input | 输入框 |
| scroll-view | 滚动视图 |
| icon | 图标 |
| checkbox | 复选框 |
| switch | 开关 |

## 配置说明

### SDKConfig

```dart
SDKConfig(
  appId: 'your_app_id',           // 应用 ID
  appSecret: 'your_app_secret',   // 应用密钥
  serverUrl: 'https://...',       // 服务端地址
  debug: false,                   // 调试模式
  logLevel: LogLevel.info,        // 日志级别
  timeout: 30000,                 // 超时时间(ms)
  maxConcurrentApplets: 3,        // 最大并发小程序数
)
```

### LogLevel

- `LogLevel.error` - 错误日志
- `LogLevel.warn` - 警告日志
- `LogLevel.info` - 信息日志
- `LogLevel.debug` - 调试日志

## 数据存储

每个小程序拥有独立的存储空间，数据相互隔离：

```dart
import 'package:microapp_flutter/microapp_flutter.dart';

final storage = StorageManager('applet_id');

// 存储数据
await storage.setString('key', 'value');
await storage.setInt('count', 10);
await storage.setBool('flag', true);
await storage.setDouble('price', 99.9);

// 读取数据
final value = await storage.getString('key');
final count = await storage.getInt('count');

// 删除数据
await storage.removeItem('key');

// 获取所有 key
final keys = await storage.getAllKeys();

// 清空存储
await storage.clear();
```

## 架构设计

### 核心模块

```
lib/
├── core/                    # 核心模块
│   ├── microapp_sdk.dart   # SDK 入口
│   ├── runtime.dart        # 运行时
│   └── config.dart         # 配置
├── engine/                  # 引擎模块
│   ├── js_engine.dart      # JavaScript 引擎
│   └── render_engine.dart  # 渲染引擎
├── bridge/                  # 桥接层
│   ├── api_bridge.dart     # API 桥接
│   ├── component_bridge.dart # 组件桥接
│   └── event_bridge.dart   # 事件桥接
├── manager/                 # 管理器
│   ├── applet_manager.dart # 小程序管理器
│   ├── package_manager.dart # 包管理器
│   └── storage_manager.dart # 存储管理器
├── models/                  # 数据模型
│   ├── applet.dart         # 小程序模型
│   └── version.dart        # 版本模型
├── widgets/                 # Widget
│   ├── applet_container.dart # 小程序容器
│   └── applet_store.dart   # 小程序商店
└── utils/                   # 工具类
    ├── logger.dart         # 日志
    └── performance.dart    # 性能监控
```

## 示例项目

完整的示例项目请参考 [examples/flutter-demo](../../examples/flutter-demo)：

```bash
cd examples/flutter-demo
flutter pub get
flutter run
```

示例包含：
- 完整的宿主应用
- 小程序商店
- Todo 小程序
- 数据统计
- 本地存储

## 常见问题

### Q: 如何添加自定义 API？

```dart
final bridge = APIBridge();
bridge.registerAPI('customMethod', (params) async {
  // 处理自定义 API
  return {'result': 'success'};
});
```

### Q: 如何添加自定义组件？

```dart
final bridge = ComponentBridge();
bridge.registerComponent(ComponentDefinition(
  name: 'custom-component',
  attributes: {'prop1': 'prop1'},
  events: ['event1'],
  builder: (props, children) {
    return CustomWidget(props: props, children: children);
  },
));
```

### Q: 小程序数据是否隔离？

是的，每个小程序的存储数据都是相互隔离的，使用 appletId 作为命名空间前缀。

## 许可证

MIT License
