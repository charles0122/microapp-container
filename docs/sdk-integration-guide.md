# MicroApp SDK 接入指南

本文档提供在各个平台应用中集成 MicroApp SDK 的详细指南。

## 目录

- [Flutter SDK 接入](#flutter-sdk-接入)
- [iOS SDK 接入](#ios-sdk-接入)
- [Android SDK 接入](#android-sdk-接入)
- [常见问题](#常见问题)

---

## Flutter SDK 接入

### 环境要求

- Flutter SDK >= 3.10.0
- Dart SDK >= 3.0.0

### 安装

#### 方式一：从 pub.dev 安装（发布后）

```yaml
dependencies:
  flutter:
    sdk: flutter
  microapp_flutter: ^1.0.0
```

#### 方式二：从本地路径安装（开发阶段）

```yaml
dependencies:
  flutter:
    sdk: flutter
  microapp_flutter:
    path: ../packages/sdk-flutter
```

### 初始化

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
    maxConcurrentApplets: 5,
  );

  runApp(const MyApp());
}
```

### 启动小程序

#### 方式一：使用 Widget

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const MicroAppletContainer(
      appletId: 'todo_app',
      initialPage: 'index',
      query: {'from': 'home'},
    ),
    fullscreenDialog: true,
  ),
);
```

#### 方式二：使用 API

```dart
await MicroAppSDK.launchApplet(
  appletId: 'todo_app',
  version: '1.0.0',
  query: {'from': 'home'},
  scene: 1001,
);
```

### 小程序商店

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const AppletStore(),
  ),
);
```

### 关闭小程序

```dart
await MicroAppSDK.closeApplet();
```

### 数据存储

```dart
final storage = StorageManager('applet_id');

// 存储
await storage.setString('key', 'value');
await storage.setInt('count', 42);
await storage.setBool('enabled', true);

// 读取
final value = await storage.getString('key');

// 清除
await storage.removeItem('key');
await storage.clear();
```

### 完整示例

```dart
import 'package:flutter/material.dart';
import 'package:microapp_flutter/microapp_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MicroAppSDK.init(
    appId: 'demo_app_id',
    appSecret: 'demo_app_secret',
    serverUrl: 'https://demo.microapp.com',
    debug: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MicroApp Demo',
      home: Scaffold(
        appBar: AppBar(title: const Text('超级应用')),
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MicroAppletContainer(
                    appletId: 'todo_app',
                  ),
                ),
              );
            },
            child: const Text('打开 Todo 小程序'),
          ),
        ),
      ),
    );
  }
}
```

详细文档：[packages/sdk-flutter/README.md](../packages/sdk-flutter/README.md)

---

## iOS SDK 接入

### 环境要求

- iOS 14.0+
- Swift 5.0+
- Xcode 12.0+

### 安装

#### 方式一：CocoaPods

```ruby
# Podfile
platform :ios, '14.0'

target 'YourApp' do
  use_frameworks!
  pod 'MicroAppSDK', '~> 1.0.0'
end
```

然后运行：

```bash
pod install
```

#### 方式二：Swift Package Manager

```swift
// Package.swift 或 Xcode 中配置
dependencies: [
    .package(url: "https://github.com/your-org/microapp-container.git", from: "1.0.0")
]
```

#### 方式三：本地路径

```swift
dependencies: [
    .package(path: "../packages/sdk-ios")
]
```

### 初始化

在 `AppDelegate.swift` 中：

```swift
import MicroAppSDK

@main
@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        MicroAppSDK.shared.initSDK(
            appId: "your_app_id",
            appSecret: "your_app_secret",
            serverUrl: "https://your-server.com",
            debug: true
        )

        return true
    }
}
```

### 启动小程序

#### 方式一：使用 ViewController

```swift
import MicroAppSDK

class HomeViewController: UIViewController {

    func openTodoApplet() {
        let appletInfo = AppletInfo(
            id: "todo_app",
            name: "待办清单",
            version: "1.0.0",
            icon: "",
            description: "高效管理待办事项"
        )

        let containerVC = MicroAppletContainerViewController(appletInfo: appletInfo)
        containerVC.query = ["from": "home"]
        containerVC.modalPresentationStyle = .fullScreen

        present(containerVC, animated: true)
    }
}
```

#### 方式二：使用 API

```swift
MicroAppSDK.shared.launchApplet(
    appletId: "todo_app",
    version: nil,
    query: ["from": "home"],
    scene: 1001
)
```

### 小程序商店

```swift
let storeVC = AppletStoreViewController()
navigationController?.pushViewController(storeVC, animated: true)
```

### 关闭小程序

```swift
MicroAppSDK.shared.closeApplet()
```

### 数据存储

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

### 完整示例

```swift
import UIKit
import MicroAppSDK

@main
@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        MicroAppSDK.shared.initSDK(
            appId: "demo_app_id",
            appSecret: "demo_app_secret",
            serverUrl: "https://demo.microapp.com",
            debug: true
        )

        return true
    }
}

class HomeViewController: UIViewController {

    private lazy var openButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("打开 Todo 小程序", for: .normal)
        button.addTarget(self, action: #selector(openTodoApplet), for: .touchUpInside)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        view.addSubview(openButton)

        openButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            openButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            openButton.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @objc func openTodoApplet() {
        let appletInfo = AppletInfo(
            id: "todo_app",
            name: "待办清单",
            version: "1.0.0",
            icon: "",
            description: "高效管理待办事项"
        )

        let containerVC = MicroAppletContainerViewController(appletInfo: appletInfo)
        containerVC.modalPresentationStyle = .fullScreen
        present(containerVC, animated: true)
    }
}
```

详细文档：[packages/sdk-ios/README.md](../packages/sdk-ios/README.md)

---

## Android SDK 接入

### 环境要求

- Kotlin 1.9+
- Android Gradle Plugin 8.0+
- 支持 Android API 24+ (Android 7.0)

### 安装

#### 方式一：从 JitPack 安装（发布后）

在 `settings.gradle` 中：

```groovy
dependencyResolutionManagement {
    repositories {
        maven { url 'https://jitpack.io' }
    }
}
```

在 `build.gradle` (Module) 中：

```groovy
dependencies {
    implementation 'com.microapp:sdk:1.0.0'
}
```

#### 方式二：本地模块引用

在 `settings.gradle` 中：

```groovy
include ':microapp-sdk'
project(':microapp-sdk').projectDir = file('../packages/sdk-android/microapp-sdk')
```

在 `build.gradle` (Module) 中：

```groovy
dependencies {
    implementation project(':microapp-sdk')
}
```

### 初始化

创建 Application 类：

```kotlin
import android.app.Application
import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.manager.StorageManager
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers

class DemoApplication : Application() {

    override fun onCreate() {
        super.onCreate()

        // 初始化存储管理器
        StorageManager.setContext(this)

        // 初始化 SDK
        CoroutineScope(Dispatchers.Main).launch {
            MicroAppSDK.init(
                appId = "your_app_id",
                appSecret = "your_app_secret",
                serverUrl = "https://your-server.com",
                debug = true
            )
        }
    }
}
```

在 `AndroidManifest.xml` 中注册：

```xml
<application
    android:name=".DemoApplication"
    ...>
</application>
```

### 启动小程序

#### 方式一：使用 Intent

```kotlin
import com.microapp.MicroAppletContainerActivity

val intent = MicroAppletContainerActivity.createIntent(
    context = this,
    appletId = "todo_app",
    version = "1.0.0",
    query = mapOf("from" to "home")
)
startActivity(intent)
```

在 `AndroidManifest.xml` 中注册 Activity：

```xml
<activity
    android:name="com.microapp.MicroAppletContainerActivity"
    android:exported="false" />
```

#### 方式二：使用 API

```kotlin
CoroutineScope(Dispatchers.Main).launch {
    MicroAppSDK.launchApplet(
        appletId = "todo_app",
        version = "1.0.0",
        query = mapOf("from" to "home"),
        scene = 1001
    )
}
```

### 小程序商店

```kotlin
import com.microapp.AppletStoreActivity

startActivity(Intent(this, AppletStoreActivity::class.java))
```

在 `AndroidManifest.xml` 中注册：

```xml
<activity
    android:name="com.microapp.AppletStoreActivity"
    android:exported="false" />
```

### 关闭小程序

```kotlin
CoroutineScope(Dispatchers.Main).launch {
    MicroAppSDK.closeApplet()
}
```

### 数据存储

```kotlin
import com.microapp.sdk.manager.StorageManager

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

### 完整示例

```kotlin
// MainActivity.kt
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
import com.microapp.MicroAppletContainerActivity
import com.microapp.sdk.MicroAppSDK
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class MainActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        findViewById<Button>(R.id.btn_open_todo).setOnClickListener {
            openTodoApplet()
        }
    }

    private fun openTodoApplet() {
        val intent = MicroAppletContainerActivity.createIntent(
            context = this,
            appletId = "todo_app"
        )
        startActivity(intent)
    }
}
```

```xml
<!-- activity_main.xml -->
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:gravity="center"
    android:orientation="vertical">

    <Button
        android:id="@+id/btn_open_todo"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text="打开 Todo 小程序" />

</LinearLayout>
```

详细文档：[packages/sdk-android/README.md](../packages/sdk-android/README.md)

---

## 常见问题

### Q: 如何配置日志级别？

**Flutter:**
```dart
await MicroAppSDK.init(
    debug: true,
    logLevel: LogLevel.debug,
);
```

**iOS:**
```swift
Logger.enabled = true
Logger.logLevel = .debug
```

**Android:**
```kotlin
// 调试模式下会自动启用详细日志
MicroAppSDK.init(debug = true)
```

### Q: 如何处理错误？

**Flutter:**
```dart
try {
    await MicroAppSDK.launchApplet(appletId: 'invalid_id');
} catch (e) {
    print('Error: $e');
}
```

**iOS:**
```swift
do {
    try await MicroAppSDK.shared.launchApplet(appletId: "invalid_id")
} catch {
    print("Error: \(error)")
}
```

**Android:**
```kotlin
try {
    MicroAppSDK.launchApplet(appletId = "invalid_id")
} catch (e: Exception) {
    Logger.e("Error", "Launch failed", e)
}
```

### Q: 如何预加载小程序？

**Flutter:**
```dart
await MicroAppSDK.preloadApplet('todo_app');
```

**iOS:**
```swift
MicroAppSDK.shared.preloadApplet("todo_app")
```

**Android:**
```kotlin
CoroutineScope(Dispatchers.Main).launch {
    MicroAppSDK.preloadApplet("todo_app")
}
```

### Q: 如何清除所有缓存？

**Flutter:**
```dart
await MicroAppSDK.clearCache();
```

**iOS:**
```swift
MicroAppSDK.shared.clearCache()
```

**Android:**
```kotlin
CoroutineScope(Dispatchers.Main).launch {
    MicroAppSDK.clearCache()
}
```

### Q: 小程序数据是否隔离？

是的，每个小程序的数据都是相互隔离的，使用 `appletId` 作为命名空间前缀，确保小程序之间的数据不会相互干扰。

### Q: 如何获取当前运行的小程序信息？

**Flutter:**
```dart
final current = MicroAppSDK.currentApplet;
print('当前小程序: ${current?.name}');
```

**iOS:**
```swift
let current = MicroAppSDK.shared.currentApplet
print("当前小程序: \(current?.name ?? "")")
```

**Android:**
```kotlin
val current = MicroAppSDK.currentApplet
Log.d("SDK", "当前小程序: ${current?.name}")
```

### Q: 如何自定义小程序容器 UI？

**Flutter:**
自定义 `MicroAppletContainer` Widget：
```dart
class CustomAppletContainer extends StatelessWidget {
    // ...
}
```

**iOS:**
继承 `MicroAppletContainerViewController`：
```swift
class CustomAppletContainerVC: MicroAppletContainerViewController {
    // ...
}
```

**Android:**
继承 `MicroAppletContainerActivity`：
```kotlin
class CustomContainerActivity : MicroAppletContainerActivity() {
    // ...
}
```

## 下一步

- 查看 [SDK 对比文档](sdk-comparison.md) 了解更多
- 运行各平台的 [示例项目](../examples)
- 参考 [技术架构文档](../.trae/documents/tech-architecture.md)
- 加入社区讨论解决问题
