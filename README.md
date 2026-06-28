# MicroApp Container - 轻应用容器SDK

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![GitHub Stars](https://img.shields.io/github/stars/your-org/microapp-container.svg?style=social)](https://github.com/your-org/microapp-container)
[![Version](https://img.shields.io/badge/version-1.0.0-green.svg)](https://github.com/your-org/microapp-container)

> 让任何App都能快速集成小程序运行能力，成为超级应用平台

## 项目简介

MicroApp Container 是一个开源的多平台小程序容器SDK，类似于 FinClip，让您的应用能够内置轻应用，成为超级应用平台。支持 iOS、Android、Flutter、React Native、Kotlin Multiplatform 等多个平台，基于现有小程序标准（微信小程序标准）构建，提供完整的开发生态。

### 核心特性

- 🌐 **多平台支持**：覆盖 iOS、Android、Flutter、React Native、KMP 等主流平台
- 🚀 **高性能运行时**：优化的 JavaScript 引擎和原生渲染
- 🔧 **完整工具链**：CLI 工具、IDE 插件、调试器、模拟器
- 📊 **管理后台**：小程序商店、版本管理、数据分析
- 🔐 **安全沙箱**：小程序隔离运行，API 权限控制
- 📦 **标准化**：兼容微信小程序标准，无缝迁移

## 快速开始

### 安装

### iOS
```swift
// Swift Package Manager
dependencies: [
    .package(url: "https://github.com/your-org/microapp-container.git", .upToNextMajor(from: "1.0.0"))
]

// 或使用本地路径
dependencies: [
    .package(path: "../packages/sdk-ios")
]
```

#### 初始化 SDK
```swift
import MicroAppSDK

// 在 AppDelegate 中初始化
MicroAppSDK.shared.initSDK(
    appId: "your_app_id",
    appSecret: "your_app_secret",
    serverUrl: "https://your-server.com",
    debug: true
)
```

#### 启动小程序
```swift
// 方式一：使用 ViewController
let containerVC = MicroAppletContainerViewController()
containerVC.appletId = "todo_app"
containerVC.query = ["from": "home"]
navigationController?.pushViewController(containerVC, animated: true)

// 方式二：使用 API
MicroAppSDK.shared.launchApplet(appletId: "todo_app")
```

详细文档：[packages/sdk-ios/README.md](packages/sdk-ios/README.md)

#### Android
```gradle
// settings.gradle
dependencyResolutionManagement {
    repositories {
        maven { url 'https://jitpack.io' }
    }
}

// build.gradle (Module)
dependencies {
    implementation 'com.microapp:sdk:1.0.0'
}
```

#### 初始化 SDK
```kotlin
import com.microapp.sdk.MicroAppSDK

// 在 Application 中初始化
class DemoApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        
        MicroAppSDK.init(
            appId = "your_app_id",
            appSecret = "your_app_secret",
            serverUrl = "https://your-server.com",
            debug = true
        )
    }
}
```

#### 启动小程序
```kotlin
// 方式一：使用 Activity
val intent = Intent(this, MicroAppletContainerActivity::class.java).apply {
    putExtra("appletId", "todo_app")
    putExtra("query", mapOf("from" to "home"))
}
startActivity(intent)

// 方式二：使用 API
MicroAppSDK.launchApplet(
    appletId = "todo_app",
    query = mapOf("from" to "home")
)
```

详细文档：[packages/sdk-android/README.md](packages/sdk-android/README.md)

#### Flutter
```yaml
dependencies:
  microapp_flutter: ^1.0.0
```

#### React Native
```bash
npm install @microapp/react-native-sdk
```

### 使用示例

```dart
// iOS/Android/Flutter 示例
import 'package:microapp_flutter/microapp_flutter.dart';

// 初始化 SDK
await MicroAppSDK.init(
  appId: 'your_app_id',
  appSecret: 'your_app_secret',
  serverUrl: 'https://your-server.com',
);

// 启动小程序
await MicroAppSDK.launchApplet(
  appletId: 'example_applet',
  query: {'from': 'home'},
);
```

```typescript
// React Native 示例
import { MicroAppSDK } from '@microapp/react-native-sdk';

// 初始化
await MicroAppSDK.init({
  appId: 'your_app_id',
  appSecret: 'your_app_secret',
  serverUrl: 'https://your-server.com',
});

// 启动小程序
await MicroAppSDK.launchApplet({
  appletId: 'example_applet',
});
```

### 开发小程序

使用 CLI 创建第一个小程序：

```bash
# 安装 CLI
npm install -g @microapp/cli

# 创建项目
microapp create my-first-applet

# 开发模式
cd my-first-applet
microapp dev

# 打包发布
microapp build
microapp publish
```

## 项目结构

```
microapp-container/
├── packages/
│   ├── sdk-ios/              # iOS SDK
│   ├── sdk-android/          # Android SDK
│   ├── sdk-flutter/          # Flutter Plugin
│   ├── sdk-react-native/     # React Native Module
│   ├── sdk-kmp/              # Kotlin Multiplatform Library
│   ├── core-runtime/         # 核心运行时（JS引擎、渲染引擎）
│   └── shared-types/         # 共享类型定义
├── services/
│   ├── gateway/              # API Gateway
│   ├── applet-service/       # 小程序服务
│   ├── user-service/         # 用户服务
│   ├── storage-service/      # 存储服务
│   ├── message-service/      # 消息服务
│   └── analytics-service/    # 分析服务
├── web/
│   ├── admin-dashboard/      # 管理后台
│   ├── applet-store/         # 小程序商店
│   └── dev-tools/            # 开发者工具
├── tools/
│   ├── cli/                  # CLI 工具
│   ├── vscode-plugin/        # VSCode 插件
│   ├── intellij-plugin/      # IntelliJ 插件
│   └── debugger/             # 调试器
├── database/
│   ├── schema/               # 数据库 Schema
│   └── migrations/           # 迁移脚本
├── examples/
│   ├── demo-applets/         # 示例小程序
│   ├── host-apps/            # 示例宿主 App
│   └── tutorials/            # 教程代码
├── docs/
│   ├── api-reference/        # API 文档
│   ├── guides/               # 开发指南
│   ├── architecture/         # 架构文档
│   └── changelog/            # 更新日志
└── .trae/
    └── documents/            # PRD和技术文档
```

## 文档

- [产品需求文档 (PRD)](.trae/documents/prd.md)
- [技术架构文档](.trae/documents/tech-architecture.md)
- [API 文档](docs/api-reference/README.md)
- [开发指南](docs/guides/README.md)

## 开发路线

### MVP 阶段（当前）
- ✅ 核心架构设计
- ✅ iOS SDK + Android SDK
- ✅ Flutter SDK
- ✅ React Native SDK
- ✅ Kotlin Multiplatform SDK
- 🔄 基础小程序运行时
- 🔄 CLI 开发工具
- 🔄 简易管理后台
- 🔄 基础 API（用户、存储、网络）

### 扩展阶段
- 🔄 基础小程序运行时
- 🔄 CLI 开发工具
- 完整 IDE 插件
- 小程序商店 UI
- 扩展 API（支付、分享、推送）
- 性能监控

### 成熟阶段
- 可视化开发工具
- AI 辅助开发
- 小程序市场
- 企业级功能
- 商业化方案

## 技术栈

- **小程序标准**：兼容微信小程序标准
- **前端框架**：React 18 + TypeScript
- **后端框架**：Node.js + Fastify / Express
- **数据库**：PostgreSQL + MongoDB + Redis
- **存储**：对象存储（MinIO / S3）
- **消息队列**：RabbitMQ
- **监控**：Prometheus + Grafana

## 贡献指南

我们欢迎社区贡献！请查看 [贡献指南](CONTRIBUTING.md) 了解如何参与项目开发。

### 开发环境设置

```bash
# 克隆项目
git clone https://github.com/your-org/microapp-container.git
cd microapp-container

# 安装依赖
npm install

# 启动开发环境
npm run dev

# 运行测试
npm test
```

## 社区

- 💬 [GitHub Discussions](https://github.com/your-org/microapp-container/discussions) - 问题讨论
- 🐛 [GitHub Issues](https://github.com/your-org/microapp-container/issues) - 问题反馈
- 📧 [邮件列表](mailto:microapp@example.com) - 邮件订阅

## 许可证

本项目采用 Apache 2.0 许可证开源。查看 [LICENSE](LICENSE) 文件了解详情。

## 致谢

感谢所有贡献者和开源社区的支持！

---

**让任何App都能成为超级应用平台！** 🚀