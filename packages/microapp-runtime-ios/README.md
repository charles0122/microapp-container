# MicroApp Runtime iOS

小程序 iOS 运行时引擎 - 完整的 WXML 渲染和 JS 执行环境。

## 功能特性

- **WXML 解析器**: 完整的 WXML 解析，支持模板、条件渲染、列表渲染
- **虚拟 DOM**: 高效的虚拟 DOM 实现，支持差异算法
- **组件映射**: 将 WXML 标签映射到原生 UIKit 组件
- **WXSS 解析器**: 支持 Flexbox 布局的样式解析
- **数据绑定**: 完整的表达式求值，支持 {{}} 插值语法
- **事件分发**: 完善的事件系统，支持冒泡和捕获
- **JS 引擎**: 基于 JavaScriptCore 的 JavaScript 执行环境
- **完整 API**: 存储、UI、导航、网络、系统 API

## 支持的组件

| 组件 | 说明 |
|------|------|
| view | 容器组件 |
| text | 文本组件 |
| button | 按钮组件 |
| image | 图片组件 |
| input | 输入框组件 |
| textarea | 多行文本输入 |
| checkbox | 复选框组件 |
| switch | 开关组件 |
| radio | 单选框组件 |
| scroll-view | 滚动视图组件 |
| swiper | 轮播组件 |
| swiper-item | 轮播项组件 |
| navigator | 导航组件 |
| icon | 图标组件 |
| progress | 进度条组件 |
| block | 块组件 |
| template | 模板组件 |

## 支持的指令

| 指令 | 说明 |
|------|------|
| wx:if | 条件渲染 |
| wx:elif | 条件渲染 |
| wx:else | 条件渲染 |
| wx:for | 列表渲染 |
| wx:for-item | 列表项变量名 |
| wx:for-index | 列表索引变量名 |
| wx:key | 列表唯一标识 |

## 安装

### CocoaPods

```ruby
pod 'MicroAppRuntime', '~> 1.0.0'
```

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/your-org/microapp-runtime-ios.git", from: "1.0.0")
]
```

## 快速开始

### 1. 初始化运行时

```swift
import MicroAppRuntime

// 在 AppDelegate 中初始化
func application(_ application: UIApplication, didFinishLaunchingWithOptions...) -> Bool {
    MicroAppRuntime.shared.initialize()
    return true
}
```

### 2. 加载小程序

```swift
let config = MiniAppConfig(
    appId: "your_app_id",
    name: "MyApp",
    pages: ["pages/index/index", "pages/detail/detail"]
)

MicroAppRuntime.shared.loadMiniApp(config: config) { result in
    switch result {
    case .success(let miniApp):
        // 小程序加载成功
        let page = miniApp.getPageContext("pages/index/index")
    case .failure(let error):
        // 处理错误
    }
}
```

### 3. 创建页面渲染器

```swift
let pageContext = PageContext(pagePath: "pages/index/index")
pageContext.wxml = """
<view class="container">
    <text>{{message}}</text>
    <button bindtap="onTap">点击我</button>
</view>
"""
pageContext.wxss = """
.container {
    display: flex;
    flex-direction: column;
    align-items: center;
}
"""

let renderer = MpPageRenderer()
renderer.pageContext = pageContext
navigationController?.pushViewController(renderer, animated: true)
```

### 4. 设置页面数据

```swift
pageContext.setData([
    "message": "Hello, MiniApp!",
    "count": 0
])
```

### 5. 注册事件处理

```swift
pageContext.registerEventHandler(event: "tap", handler: "onTap")

// 实现事件处理
extension ViewController: PageDelegate {
    @objc func onTap() {
        // 处理点击事件
    }
}
```

## API 参考

### StorageAPI

```swift
// 设置数据
MpStorage.shared.set("value", forKey: "key")
MpStorage.shared.set(["name": "test"], forKey: "user")

// 获取数据
let value = MpStorage.shared.get("key")
let name = MpStorage.shared.getString("name")

// 删除数据
MpStorage.shared.remove("key")

// 清空所有数据
MpStorage.shared.clear()
```

### NavigationAPI

```swift
// 导航到页面
NavigationAPI().navigateTo(["url": "pages/detail/detail", "params": ["id": 123]])

// 返回
NavigationAPI().navigateBack(["delta": 1])

// 切换 Tab
NavigationAPI().switchTab(["url": "pages/index/index"])

// 重定向
NavigationAPI().redirectTo(["url": "pages/index/index"])

// 重启
NavigationAPI().reLaunch(["url": "pages/index/index"])
```

### NetworkAPI

```swift
// 发送请求
NetworkAPI().request([
    "url": "https://api.example.com/data",
    "method": "GET",
    "header": ["Authorization": "Bearer token"],
    "data": ["key": "value"]
]) { result in
    switch result {
    case .success(let data):
        print(data)
    case .failure(let error):
        print(error)
    }
}
```

### SystemAPI

```swift
// 获取系统信息
SystemAPI().getSystemInfo { result in
    if case .success(let info) = result {
        print(info["platform"])  // "ios"
        print(info["system"])    // "14.0"
    }
}

// 获取设备信息
let deviceInfo = SystemAPI().getDeviceInfo()

// 设置屏幕亮度
SystemAPI().setScreenBrightness(["value": 0.5])

// 获取剪贴板
let clipboard = SystemAPI().getClipboardData()

// 设置剪贴板
SystemAPI().setClipboardData(["data": "Hello"])
```

## 架构设计

```
┌─────────────────────────────────────────┐
│           MicroAppRuntime               │
├─────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────────┐   │
│  │   Engine    │  │      API        │   │
│  │  JSEngine   │  │ Storage/Navigation│  │
│  │  (JSC)      │  │ Network/System   │  │
│  └─────────────┘  └─────────────────┘   │
├─────────────────────────────────────────┤
│           Rendering Pipeline           │
│  ┌─────────┐ ┌─────────┐ ┌──────────┐  │
│  │ Wxml    │ │Virtual  │ │Component │  │
│  │ Parser  │→│  DOM    │→│ Mapper    │  │
│  └─────────┘ └─────────┘ └──────────┘  │
│       ↓              ↓            ↓      │
│  ┌─────────┐ ┌─────────┐ ┌──────────┐  │
│  │ Style   │ │Data     │ │  Event   │  │
│  │ Parser  │ │Binding  │ │Dispatcher│  │
│  └─────────┘ └─────────┘ └──────────┘  │
├─────────────────────────────────────────┤
│            Runtime Context              │
│  ┌─────────┐ ┌─────────┐ ┌──────────┐  │
│  │  App    │ │  Page   │ │Component │  │
│  │Context  │ │Context  │ │ Context  │  │
│  └─────────┘ └─────────┘ └──────────┘  │
├─────────────────────────────────────────┤
│              UIKit Views                │
│  MpView, MpText, MpButton, MpImage...   │
└─────────────────────────────────────────┘
```

## 渲染流程

1. **WXML 解析**: 将 WXML 字符串解析为 AST
2. **模板解析**: 提取并解析 `<template>` 定义
3. **虚拟 DOM 构建**: 将 AST 转换为虚拟 DOM 节点
4. **条件/列表处理**: 处理 `wx:if`、`wx:for` 等指令
5. **样式解析**: 将 WXSS 解析为样式字典
6. **组件映射**: 将虚拟 DOM 节点映射为 UIKit 视图
7. **事件绑定**: 注册事件处理器
8. **布局计算**: 应用 Flexbox 布局约束

## 数据绑定

支持的数据绑定语法：

```xml
<!-- 简单绑定 -->
<text>{{message}}</text>

<!-- 属性绑定 -->
<view hidden="{{isHidden}}">

<!-- 条件绑定 -->
<view wx:if="{{count > 0}}">

<!-- 列表绑定 -->
<view wx:for="{{items}}" wx:for-item="item" wx:key="id">

<!-- 三元运算 -->
<text>{{condition ? 'yes' : 'no'}}</text>

<!-- 运算 -->
<text>{{a + b}}</text>

<!-- 比较 -->
<view wx:if="{{status === 'active'}}">
```

## 事件处理

```xml
<button bindtap="onTap">点击</button>
<button catchtap="onCatchTap">阻止冒泡</button>
<input bindinput="onInput" bindfocus="onFocus" bindblur="onBlur"/>
<checkbox bindchange="onChange"/>
<switch bindchange="onSwitchChange"/>
<scroll-view bindscrolltoupper="onScrollToUpper" bindscrolltolower="onScrollToLower"/>
```

## 样式支持

### Flexbox 布局

```css
.container {
    display: flex;
    flex-direction: row;
    justify-content: center;
    align-items: center;
    flex-wrap: wrap;
}
```

### 单位支持

- `px`: 像素
- `rpx`: 响应式像素（基于屏幕宽度）
- `%`: 百分比

### 常用样式

```css
.box {
    width: 200px;
    height: 100px;
    margin: 10px;
    padding: 10px;
    background-color: #ffffff;
    border-radius: 8px;
    border-width: 1px;
    border-color: #cccccc;
    font-size: 14px;
    color: #333333;
}
```

## 性能优化

1. **虚拟 DOM 差异更新**: 只更新变化的节点
2. **图片缓存**: 自动缓存已加载的图片
3. **懒加载**: 支持图片懒加载
4. **事件委托**: 使用事件委托减少监听器数量

## 注意事项

1. 所有 UI 操作必须在主线程进行
2. 使用 `setData` 触发页面更新，而非直接修改 data
3. WXSS 不支持所有 CSS 属性，请参考组件文档
4. 网络请求需要配置合法域名

## License

MIT License
