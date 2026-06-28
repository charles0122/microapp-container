# 快速开始指南

本指南将帮助您快速了解和使用 MicroApp Container SDK。

## 项目概览

MicroApp Container 是一个多平台小程序容器SDK，包含以下核心组件：

### 1. 核心运行时（packages/core-runtime）
- **JavaScript引擎**：运行小程序代码
- **渲染引擎**：渲染小程序界面
- **桥接层**：连接JS和原生能力
- **管理器**：小程序生命周期管理

### 2. SDK包（packages/sdk-*）
- **Flutter Plugin** - [sdk-flutter](../packages/sdk-flutter)
- **iOS SDK** - [sdk-ios](../packages/sdk-ios)
- **Android SDK** - [sdk-android](../packages/sdk-android)
- React Native Module (待开发)
- Kotlin Multiplatform Library (待开发)

### 3. 后端服务（services/*）
- API Gateway
- 小程序服务
- 用户服务
- 存储服务
- 分析服务

### 4. Web应用（web/*）
- 管理后台
- 小程序商店

### 5. 开发工具（tools/*）
- CLI工具
- IDE插件

## 快速开始

### 前置要求

- Node.js 18.0+
- npm 9.0+ 或 yarn 1.22+
- Docker 20.10+ (可选)

### 1. 安装项目

```bash
# 克隆项目
git clone https://github.com/your-org/microapp-container.git
cd microapp-container

# 安装依赖
npm install
```

### 2. 启动开发环境

```bash
# 启动所有服务（需要Docker）
npm run docker:up

# 或手动启动服务
npm run dev
```

### 3. 创建第一个小程序

```bash
# 安装CLI工具
npm install -g @microapp/cli

# 创建项目
microapp create my-first-applet

# 进入项目目录
cd my-first-applet

# 启动开发模式
microapp dev
```

### 4. 构建小程序

```bash
# 打包小程序
microapp build

# 发布到平台
microapp publish
```

## 架构说明

### 小程序标准

我们兼容微信小程序标准，支持：

- **WXML**：页面结构语言
- **WXSS**：样式语言
- **JavaScript**：逻辑语言
- **JSON**：配置语言

### API支持

核心API包括：

- **网络**：request, downloadFile, uploadFile
- **存储**：setStorage, getStorage, removeStorage
- **界面**：showToast, showModal, showLoading
- **导航**：navigateTo, navigateBack, redirectTo
- **系统**：getSystemInfo, getNetworkType

### 组件支持

标准组件：

- **view**：容器组件
- **text**：文本组件
- **image**：图片组件
- **button**：按钮组件
- **input**：输入组件
- **scroll-view**：滚动容器

## 开发流程

### 1. 小程序开发

```
创建项目 → 编写代码 → 实时预览 → 调试修复 → 打包构建 → 发布审核
```

### 2. App集成

```
下载SDK → 集成到项目 → 配置服务 → 初始化SDK → 用户使用小程序
```

## 示例代码

### Flutter SDK 集成示例

#### 1. 添加依赖

```yaml
dependencies:
  microapp_flutter: ^1.0.0
```

#### 2. 初始化 SDK

```dart
import 'package:microapp_flutter/microapp_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MicroAppSDK.init(
    appId: 'your_app_id',
    appSecret: 'your_app_secret',
    serverUrl: 'https://your-server.com',
    debug: true,
  );

  runApp(const MyApp());
}
```

#### 3. 启动小程序

```dart
// 使用 Widget 方式
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const MicroAppletContainer(
      appletId: 'todo_app',
    ),
    fullscreenDialog: true,
  ),
);

// 或使用 API 方式
await MicroAppSDK.launchApplet(appletId: 'todo_app');
```

#### 4. 使用小程序商店

```dart
import 'package:microapp_flutter/microapp_flutter.dart';

class StorePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const AppletStore();
  }
}
```

完整的 Flutter 示例请参考 [examples/flutter-demo](../examples/flutter-demo)。

### TypeScript SDK 示例

#### 初始化SDK

```typescript
import { MicroAppSDK } from '@microapp/core-runtime';

// 初始化SDK
await MicroAppSDK.init({
  appId: 'your_app_id',
  appSecret: 'your_app_secret',
  serverUrl: 'https://your-server.com',
  platform: 'web',
  debug: true,
});
```

#### 启动小程序

```typescript
// 启动小程序
await MicroAppSDK.launchApplet({
  appletId: 'example_applet',
  query: { from: 'home' },
  scene: 1001,
});
```

### 小程序代码示例

```javascript
// app.js
App({
  onLaunch() {
    console.log('小程序启动');
  },
  globalData: {
    userInfo: null
  }
});

// pages/index/index.js
Page({
  data: {
    message: 'Hello MicroApp!'
  },
  onLoad() {
    console.log('页面加载');
  },
  handleClick() {
    wx.showToast({
      title: '点击成功',
      icon: 'success'
    });
  }
});
```

## 配置文件

### app.json

```json
{
  "pages": [
    "pages/index/index"
  ],
  "window": {
    "navigationBarTitleText": "我的小程序",
    "navigationBarBackgroundColor": "#2563EB"
  }
}
```

### project.config.json

```json
{
  "appid": "demo_applet_001",
  "projectname": "my-first-applet",
  "setting": {
    "urlCheck": true,
    "es6": true
  }
}
```

## 调试技巧

### 使用开发者工具

1. 实时预览：自动刷新显示最新代码效果
2. 控制台：查看日志输出
3. 网络监控：检查API请求
4. 性能分析：追踪性能指标

### 使用调试器

```bash
# 启动调试模式
microapp dev --debug

# 连接远程调试器
microapp debug --port 8080
```

## 发布流程

### 1. 打包

```bash
microapp build --production
```

### 2. 上传

```bash
microapp upload --version 1.0.0
```

### 3. 审核

提交到管理后台，等待审核。

### 4. 发布

审核通过后发布到小程序商店。

## 下一步

- 查看 [API文档](docs/api-reference)
- 阅读 [开发指南](docs/guides)
- 了解 [架构设计](.trae/documents/tech-architecture.md)
- 参考 [示例项目](examples)

## 常见问题

### Q: 如何添加自定义API？

A: 在SDK中注册自定义API：

```typescript
sdk.registerAPI('customFunction', async (params) => {
  // 实现自定义逻辑
  return { result: 'success' };
});
```

### Q: 如何支持新组件？

A: 注册自定义组件：

```typescript
bridge.registerComponent({
  name: 'custom-view',
  attributes: { 'class': 'className' },
  events: ['tap'],
  platformImpl: 'div'
});
```

### Q: 如何调试性能问题？

A: 使用性能分析工具：

```typescript
const tracker = new PerformanceTracker();
const startTime = tracker.startMeasure('launch');
// ... 执行代码
tracker.endMeasure('launch', startTime);
```

## 社区支持

- GitHub Issues: 问题反馈
- GitHub Discussions: 技术讨论
- 文档网站: 完整文档

---

祝您开发顺利！如有问题，欢迎随时联系我们。