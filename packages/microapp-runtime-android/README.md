# MicroApp Runtime Android SDK

微信小程序 Android 运行时引擎，实现完整的 WXML 渲染和 WXSS 样式解析。

## 功能特性

- **WXML 解析引擎** - 将 WXML 字符串解析为 AST 抽象语法树
- **虚拟 DOM** - 高效的虚拟 DOM 实现，支持 diff 算法
- **组件映射** - 完整的小程序组件到 Android View 的映射
- **WXSS 样式解析** - 支持 Flexbox 布局和常用样式属性
- **数据绑定** - 支持 {{}} 插值表达式和三元运算
- **事件分发** - 完善的事件处理机制
- **JS 引擎** - V8/Hermes JavaScript 引擎集成
- **平台 API** - 存储、导航、网络、系统等 API 实现

## 项目结构

```
microapp-runtime-android/
├── src/main/java/com/microapp/runtime/
│   ├── MicroAppRuntime.kt            # 运行时入口
│   ├── MicroAppActivity.kt           # 页面 Activity
│   ├── rendering/                    # 渲染引擎
│   │   ├── WxmlParser.kt            # WXML 解析器
│   │   ├── VirtualDOM.kt            # 虚拟 DOM
│   │   ├── ComponentMapper.kt       # 组件映射
│   │   ├── StyleParser.kt           # WXSS 解析器
│   │   ├── DataBinding.kt           # 数据绑定
│   │   └── EventDispatcher.kt       # 事件分发
│   ├── engine/                      # JS 引擎
│   │   ├── JSEngine.kt              # JS 引擎接口
│   │   └── V8Engine.kt              # V8 实现
│   ├── api/                         # API 实现
│   │   ├── StorageAPI.kt           # 存储 API
│   │   ├── UIAPI.kt                # UI API
│   │   ├── NavigationAPI.kt        # 导航 API
│   │   ├── NetworkAPI.kt           # 网络 API
│   │   └── SystemAPI.kt           # 系统 API
│   ├── runtime/                    # 运行时上下文
│   │   ├── AppContext.kt          # App 上下文
│   │   ├── PageContext.kt         # Page 上下文
│   │   └── ComponentContext.kt    # 组件上下文
│   └── view/                       # Android 视图组件
│       ├── MpView.kt              # View 组件
│       ├── MpTextView.kt          # Text 组件
│       ├── MpButton.kt            # Button 组件
│       ├── MpImageView.kt         # Image 组件
│       ├── MpEditText.kt          # Input 组件
│       ├── MpCheckBox.kt          # Checkbox 组件
│       ├── MpSwitch.kt            # Switch 组件
│       ├── MpScrollView.kt        # ScrollView 组件
│       ├── MpRecyclerView.kt      # 列表组件
│       └── MpPageRenderer.kt      # 页面渲染器
├── build.gradle
├── proguard-rules.pro
└── README.md
```

## 快速开始

### 添加依赖

```groovy
dependencies {
    implementation project(':microapp-runtime-android')
}
```

### 初始化运行时

```kotlin
// Application 中初始化
class MyApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        MicroAppRuntime.initialize(this)
    }
}
```

### 加载小程序页面

```kotlin
val runtime = MicroAppRuntime.getInstance(context)
val pageContext = runtime.appContext.createPageContext("/pages/index/index")
```

## 核心模块说明

### WXML 解析器

WXML 解析器负责将 WXML 模板字符串解析为抽象语法树 (AST)，支持以下节点类型：

- `WxmlElement` - 元素节点
- `WxmlText` - 文本节点
- `WxmlInterpolation` - 插值表达式节点

```kotlin
val parser = WxmlParser()
val ast = parser.parse(wxmlString)
```

### 虚拟 DOM

虚拟 DOM 提供高效的 DOM 更新机制，通过 diff 算法计算最小更新：

```kotlin
val vnode = VNode.element("view") {
    children.add(VNode.text("Hello"))
}
```

### 组件映射

支持的 WXML 组件：

| WXML 标签 | Android 组件 |
|-----------|-------------|
| view | LinearLayout |
| text | TextView |
| button | MaterialButton |
| image | ImageView |
| input | EditText |
| checkbox | CheckBox |
| switch | Switch |
| scroll-view | ScrollView |
| swiper | ViewPager |

### WXSS 样式

支持的样式属性：

- 布局：display, flex-direction, justify-content, align-items, flex
- 尺寸：width, height, margin, padding
- 外观：color, background-color, border-radius
- 文本：font-size, text-align

支持 rpx 单位自动转换：

```kotlin
val style = "width: 750rpx"
val parsed = styleParser.convertUnit(style) // 输出 px 值
```

### 数据绑定

支持以下表达式：

- 插值：`{{variable}}`
- 三元运算：`{{condition ? trueValue : falseValue}}`
- 算术运算：`{{a + b}}`
- 比较运算：`{{a > b}}`
- 属性访问：`{{obj.property}}`

## API 文档

### StorageAPI

```kotlin
val storage = StorageAPI(context)
storage.setItem("key", "value")
val value = storage.getItem("key")
storage.removeItem("key")
```

### UIAPI

```kotlin
val ui = UIAPI(context)
ui.showToast("Hello")
ui.showLoading("加载中")
ui.hideLoading()
```

### NavigationAPI

```kotlin
val nav = NavigationAPI(context)
nav.navigateTo("/pages/detail/detail")
nav.navigateBack()
nav.switchTab("/pages/index/index")
```

### NetworkAPI

```kotlin
val network = NetworkAPI(context)
network.get("https://api.example.com/data") { response ->
    if (response.isSuccess) {
        println(response.data)
    }
}

network.post("https://api.example.com/submit", data) { response ->
    // 处理响应
}
```

### SystemAPI

```kotlin
val system = SystemAPI(context)
val deviceInfo = system.getDeviceInfo()
val systemInfo = system.getSystemInfo()
```

## 事件处理

### 绑定事件

```xml
<button bindtap="onTap">点击</button>
<input bindinput="onInput" />
```

### 事件类型

- `bindtap` - 点击事件
- `bindinput` - 输入事件
- `bindchange` - 变化事件
- `bindfocus` - 焦点事件
- `bindblur` - 失焦事件
- `touchstart` - 触摸开始
- `touchmove` - 触摸移动
- `touchend` - 触摸结束

## 页面渲染

```kotlin
val renderer = MpPageRenderer(
    context = this,
    pageContext = pageContext,
    wxml = wxmlString,
    wxss = wxssString
)

setContentView(renderer)

// 更新数据
renderer.updateData(newData)
```

## 配置清单文件

在 `AndroidManifest.xml` 中注册：

```xml
<application
    android:name=".MicroAppApplication">
    <activity
        android:name=".MicroAppActivity"
        android:exported="true">
        <intent-filter>
            <action android:name="android.intent.action.MAIN" />
        </intent-filter>
    </activity>
</application>
```

## 系统要求

- Android API 24+ (Android 7.0)
- Kotlin 1.9+
- Gradle 8.0+

## 许可证

MIT License