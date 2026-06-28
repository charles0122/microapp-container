# MicroApp Flutter SDK 示例应用

这是一个展示如何在 Flutter 应用中集成 MicroApp 小程序容器 SDK 的示例项目。

## 功能特性

- 小程序商店：浏览和搜索小程序
- 小程序运行：完整的小程序运行环境
- 待办清单小程序：功能完整的 Todo 示例
- 数据统计：任务完成情况可视化
- 本地存储：小程序数据持久化

## 快速开始

### 环境要求

- Flutter SDK >= 3.10.0
- Dart SDK >= 3.0.0

### 安装依赖

```bash
cd examples/flutter-demo
flutter pub get
```

### 运行应用

```bash
flutter run
```

## 项目结构

```
lib/
├── main.dart                    # 应用入口，初始化 SDK
└── pages/
    ├── home_page.dart           # 首页，快捷入口和最近使用
    ├── applet_store_page.dart   # 小程序商店页面
    └── profile_page.dart        # 个人中心页面
```

## SDK 集成步骤

### 1. 添加依赖

在 `pubspec.yaml` 中添加：

```yaml
dependencies:
  flutter:
    sdk: flutter
  microapp_flutter:
    path: ../../packages/sdk-flutter  # 或使用 pub.dev 版本
```

### 2. 初始化 SDK

在应用启动时初始化：

```dart
import 'package:microapp_flutter/microapp_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MicroAppSDK.init(
    appId: 'your_app_id',
    appSecret: 'your_app_secret',
    serverUrl: 'https://your-server.com',
    debug: true,
    logLevel: LogLevel.info,
  );

  runApp(const MyApp());
}
```

### 3. 打开小程序

```dart
import 'package:microapp_flutter/microapp_flutter.dart';

// 方式一：使用 Widget
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => MicroAppletContainer(
      appletId: 'todo_app',
      initialPage: 'index',
      query: {'from': 'home'},
    ),
    fullscreenDialog: true,
  ),
);

// 方式二：使用 API
await MicroAppSDK.launchApplet(
  appletId: 'todo_app',
  version: '1.0.0',
  query: {'from': 'home'},
);
```

### 4. 使用小程序商店组件

```dart
import 'package:microapp_flutter/microapp_flutter.dart';

class AppletStorePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const AppletStore();
  }
}
```

## Todo 小程序功能

示例内置的待办清单小程序包含以下功能：

- ✅ 添加待办事项
- ✅ 标记完成/未完成
- ✅ 删除待办（左滑删除）
- ✅ 隐藏/显示已完成
- ✅ 清除已完成任务
- ✅ 数据持久化存储
- ✅ 完成进度统计
- ✅ 数据可视化图表
- ✅ 小程序设置页面

## API 参考

### MicroAppSDK

| 方法 | 说明 |
|------|------|
| `MicroAppSDK.init()` | 初始化 SDK |
| `MicroAppSDK.launchApplet()` | 启动小程序 |
| `MicroAppSDK.closeApplet()` | 关闭当前小程序 |
| `MicroAppSDK.preloadApplet()` | 预加载小程序 |
| `MicroAppSDK.clearCache()` | 清除缓存 |
| `MicroAppSDK.currentApplet` | 获取当前小程序 |
| `MicroAppSDK.isInitialized` | SDK 是否已初始化 |

### Widget

| Widget | 说明 |
|--------|------|
| `MicroAppletContainer` | 小程序容器 Widget |
| `AppletStore` | 小程序商店 Widget |

## 配置选项

### SDKConfig

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| appId | String | - | 应用 ID |
| appSecret | String | - | 应用密钥 |
| serverUrl | String | - | 服务端地址 |
| debug | bool | false | 是否开启调试模式 |
| logLevel | LogLevel | info | 日志级别 |
| timeout | int | 30000 | 网络超时时间(ms) |
| maxConcurrentApplets | int | 3 | 最大并发小程序数 |

## 数据存储

每个小程序都有独立的存储空间，使用 `StorageManager` 进行数据管理：

```dart
final storage = StorageManager('applet_id');

// 存储数据
await storage.setString('key', 'value');
await storage.setInt('count', 10);
await storage.setBool('flag', true);

// 读取数据
final value = await storage.getString('key');
final count = await storage.getInt('count');

// 删除数据
await storage.removeItem('key');

// 清除所有数据
await storage.clear();
```

## 更多信息

- [SDK 文档](../../packages/sdk-flutter/README.md)
- [项目 README](../../README.md)

## License

MIT License
