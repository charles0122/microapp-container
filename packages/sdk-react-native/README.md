# MicroApp React Native SDK

类似 FinClip 的 React Native 小程序容器 SDK，让 React Native 应用能够集成小程序运行能力。

## 特性

- 🚀 **高性能**：原生渲染，流畅体验
- 🔒 **安全可靠**：沙箱隔离，安全可控
- 📱 **跨平台**：iOS/Android 一套代码
- 🔌 **易集成**：简单 API，快速上手
- 🎨 **TypeScript**：完整类型支持

## 安装

```bash
npm install microapp-react-native
# 或
yarn add microapp-react-native
```

### 依赖要求

- React Native >= 0.70.0
- React >= 18.0.0
- @react-native-async-storage/async-storage >= 1.21.0
- @react-navigation/native >= 6.0.0

## 快速开始

### 1. SDK 初始化

```typescript
import { MicroAppSDK } from 'microapp-react-native';

MicroAppSDK.init({
  appId: 'your_app_id',
  appSecret: 'your_app_secret',
  serverUrl: 'https://api.microapp.com',
  debug: true,
});
```

### 2. 使用小程序容器

```typescript
import { MicroAppContainer } from 'microapp-react-native';

function MyApp() {
  return (
    <MicroAppContainer
      appletId="todo_app"
      initialPage="/pages/index/index"
      query={{ from: 'home' }}
      onLoad={(info) => console.log('Loaded:', info)}
      onError={(error) => console.error('Error:', error)}
      onClose={() => console.log('Closed')}
    />
  );
}
```

### 3. 使用小程序商店

```typescript
import { AppletStore } from 'microapp-react-native';

function StoreScreen() {
  const handleSelect = (applet) => {
    console.log('Selected:', applet);
    // 打开小程序
  };

  return (
    <AppletStore
      onAppletSelect={handleSelect}
      showSearch={true}
      showCategories={true}
    />
  );
}
```

### 4. 使用 Hook

```typescript
import { useMicroApp, useStorage } from 'microapp-react-native';

function MyComponent({ appletId }) {
  const { appletInfo, loading, error, launchApplet, closeApplet } = useMicroApp(appletId);
  const storage = useStorage(appletId);

  // 存储数据
  const saveData = async () => {
    await storage.setItem('key', 'value');
    const value = await storage.getItem('key');
  };

  return (
    // ...
  );
}
```

## API 文档

### MicroAppSDK

SDK 主类，提供小程序管理功能。

#### `init(config: SDKConfig): Promise<void>`

初始化 SDK。

```typescript
MicroAppSDK.init({
  appId: 'app_id',
  appSecret: 'app_secret',
  serverUrl: 'https://api.microapp.com',
  debug: true,
  env: 'production',
  timeout: 30000,
});
```

#### `launchApplet(appletId: string, options?: LaunchOptions): Promise<AppletInfo>`

启动小程序。

```typescript
const info = await MicroAppSDK.launchApplet('todo_app', {
  page: '/pages/index/index',
  query: { from: 'home' },
});
```

#### `closeApplet(): Promise<void>`

关闭当前小程序。

```typescript
await MicroAppSDK.closeApplet();
```

#### `preloadApplet(appletId: string): Promise<void>`

预加载小程序。

```typescript
await MicroAppSDK.preloadApplet('todo_app');
```

#### `clearCache(): Promise<void>`

清除所有缓存。

```typescript
await MicroAppSDK.clearCache();
```

#### `getCurrentApplet(): AppletInfo | null`

获取当前小程序信息。

```typescript
const current = MicroAppSDK.getCurrentApplet();
```

#### `isInitialized(): boolean`

检查 SDK 是否已初始化。

```typescript
const ready = MicroAppSDK.isInitialized();
```

### MicroAppContainer

小程序容器组件。

#### Props

| 属性 | 类型 | 描述 |
|------|------|------|
| appletId | string | 小程序 ID |
| initialPage | string | 初始页面路径 |
| query | Record<string, string> | 页面参数 |
| onLoad | (info: AppletInfo) => void | 加载完成回调 |
| onError | (error: AppletError) => void | 错误回调 |
| onClose | () => void | 关闭回调 |
| style | ViewStyle | 容器样式 |

### AppletStore

小程序商店组件。

#### Props

| 属性 | 类型 | 描述 |
|------|------|------|
| onAppletSelect | (applet: AppletInfo) => void | 选择小程序回调 |
| categories | string[] | 显示的分类 |
| showSearch | boolean | 是否显示搜索 |
| showCategories | boolean | 是否显示分类栏 |

### Hooks

#### `useMicroApp(appletId: string, options?: LaunchOptions)`

小程序操作 Hook。

```typescript
const {
  appletInfo,    // AppletInfo | null
  loading,       // boolean
  error,         // AppletError | null
  status,        // AppletStatus
  launchApplet,  // (options?) => Promise
  closeApplet,   // () => Promise
  preloadApplet, // () => Promise
  refreshApplet, // () => Promise
} = useMicroApp('todo_app');
```

#### `useStorage(appletId: string)`

存储操作 Hook。

```typescript
const {
  getItem,       // <T>(key) => Promise<T | null>
  setItem,       // <T>(key, value) => Promise<void>
  removeItem,    // (key) => Promise<void>
  clear,         // () => Promise<void>
  getAllKeys,    // () => Promise<string[]>
} = useStorage('todo_app');
```

## 原生模块

### iOS 配置

1. 在 `ios/Podfile` 中添加：

```ruby
pod 'MicroAppModule', :path => '../node_modules/microapp-react-native/ios'
```

2. 创建 Swift Bridging Header 并包含 `MicroAppBridge.m`

### Android 配置

1. 在 `android/settings.gradle` 中添加：

```groovy
include ':microapp-react-native'
project(':microapp-react-native').projectDir = new File(rootProject.projectDir, '../node_modules/microapp-react-native/android')
```

2. 在 `android/app/build.gradle` 中添加：

```groovy
dependencies {
  implementation project(':microapp-react-native')
}
```

3. 在 `MainApplication.kt` 中注册：

```kotlin
import com.microapp.sdk.MicroAppPackage

override fun getPackages(): List<ReactPackage> {
  return PackageList(this).packages.apply {
    add(MicroAppPackage())
  }
}
```

## 类型定义

### AppletInfo

```typescript
interface AppletInfo {
  id: string;
  name: string;
  version: string;
  status: AppletStatus;
  launchOptions?: LaunchOptions;
}
```

### AppletStatus

```typescript
enum AppletStatus {
  IDLE = 'idle',
  LOADING = 'loading',
  RUNNING = 'running',
  ERROR = 'error',
  CLOSED = 'closed',
}
```

### SDKConfig

```typescript
interface SDKConfig {
  appId: string;
  appSecret: string;
  serverUrl: string;
  debug?: boolean;
  env?: 'production' | 'development' | 'test';
  timeout?: number;
  cacheDir?: string;
}
```

## 示例应用

参考 `example/` 目录下的完整示例。

### 运行示例

```bash
cd example
npm install
# iOS
cd ios && pod install && cd ..
npm start
# Android
npm run android
```

## 注意事项

1. 确保在启动任何小程序之前调用 `MicroAppSDK.init()`
2. iOS 13+ 需要在 Info.plist 中添加隐私描述
3. Android 需要请求存储权限（如需使用文件相关功能）

## 许可证

MIT License

## 支持

- 提交 Issue: https://github.com/microapp/microapp-react-native/issues
- 文档: https://docs.microapp.com
