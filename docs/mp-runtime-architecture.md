# MicroApp 自研小程序运行时架构文档

## 📅 日期：2026年6月28日
## 🎯 目标：实现"一端编写，多端渲染"的小程序技术栈

---

## 🎯 核心架构设计

### 1. 整体架构

```
┌─────────────────────────────────────────────────────────────┐
│                    小程序包（统一格式）                          │
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   app.js    │  │  app.json   │  │  app.wxss   │     │
│  │  (逻辑层)   │  │  (配置层)   │  │  (样式层)   │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│                                                             │
│  ┌──────────────┐  ┌──────────────┐                       │
│  │ pages/index/ │  │ components/  │                       │
│  │   index.js   │  │   *.js      │                       │
│  │   index.wxml │  │   *.wxml    │                       │
│  │   index.wxss │  │   *.wxss    │                       │
│  └──────────────┘  └──────────────┘                       │
└─────────────────────────────────────────────────────────────┘
                          ↓
        ┌─────────────────────────────────────┐
        │         JavaScript 引擎层              │
        │                                       │
        │  ┌─────────┐ ┌─────────┐ ┌─────────┐ │
        │  │ QuickJS │ │  V8/Hermes│ │   JSC   │ │
        │  │(跨平台) │ │(Android) │ │  (iOS)  │ │
        │  └─────────┘ └─────────┘ └─────────┘ │
        └─────────────────────────────────────┘
                          ↓
        ┌─────────────────────────────────────┐
        │          渲染引擎层（各平台独立）        │
        │                                       │
        │  ┌─────────┐ ┌─────────┐ ┌─────────┐ │
        │  │ Flutter  │ │   UIKit  │ │ Android │ │
        │  │ Widget  │ │   View  │ │   View  │ │
        │  └─────────┘ └─────────┘ └─────────┘ │
        │                                       │
        │  ┌─────────────────────────────────┐ │
        │  │   WXML Parser → VDOM → Widget   │ │
        │  │   WXSS Parser → Style → Layout  │ │
        │  │   Data Binding → Reactive UI     │ │
        │  │   Event Dispatcher → Handlers    │ │
        │  └─────────────────────────────────┘ │
        └─────────────────────────────────────┘
                          ↓
        ┌─────────────────────────────────────┐
        │           原生平台层                    │
        │                                       │
        │  Flutter Widget / UIKit / Android View│
        └─────────────────────────────────────┘
```

---

## 🗂️ 目录结构

```
/workspace/
├── docs/                               # 文档
│   ├── mp-dsl-spec.md                 # 小程序 DSL 规范
│   ├── mp-runtime-architecture.md     # 运行时架构文档
│   └── ...
├── examples/
│   ├── todo-app/                      # Todo 小程序示例
│   │   ├── app.js
│   │   ├── app.json
│   │   ├── app.wxss
│   │   └── pages/index/
│   │       ├── index.js
│   │       ├── index.wxml
│   │       ├── index.wxss
│   │       └── index.json
│   └── ...
└── packages/
    ├── microapp-runtime/              # Flutter 运行时
    │   └── lib/src/
    │       ├── rendering/              # 渲染引擎
    │       │   ├── wxml_parser.dart
    │       │   ├── virtual_dom.dart
    │       │   ├── component_mapper.dart
    │       │   ├── style_parser.dart
    │       │   ├── data_binding.dart
    │       │   └── event_dispatcher.dart
    │       ├── engine/                # JS 引擎
    │       │   ├── js_engine.dart
    │       │   └── quickjs_engine.dart
    │       ├── api/                  # API 实现
    │       │   ├── storage_api.dart
    │       │   ├── ui_api.dart
    │       │   ├── navigation_api.dart
    │       │   ├── network_api.dart
    │       │   └── system_api.dart
    │       └── runtime/              # 运行时上下文
    │           ├── app_context.dart
    │           ├── page_context.dart
    │           └── component_context.dart
    ├── microapp-runtime-ios/          # iOS 运行时
    │   └── Sources/
    │       ├── Rendering/             # 渲染引擎
    │       ├── Engine/              # JS 引擎
    │       ├── API/                # API 实现
    │       └── Runtime/            # 运行时上下文
    ├── microapp-runtime-android/       # Android 运行时
    │   └── src/main/java/com/microapp/runtime/
    │       ├── rendering/          # 渲染引擎
    │       ├── engine/            # JS 引擎
    │       ├── api/              # API 实现
    │       └── runtime/          # 运行时上下文
    ├── sdk-flutter/              # Flutter SDK
    ├── sdk-ios/                  # iOS SDK
    └── sdk-android/              # Android SDK
```

---

## 🔧 核心模块详解

### 1. WXML 解析器

**功能**：将 WXML 字符串解析为 AST（抽象语法树）

```
输入: "<view class='container'><text>{{message}}</text></view>"
         ↓
输出: WxmlElement {
               tag: "view",
               attrs: {"class": "container"},
               children: [
                 WxmlElement {
                   tag: "text",
                   children: [
                     WxmlInterpolation { expression: "message" }
                   ]
                 }
               ]
             }
```

**实现要点**：
- 递归下降解析器
- 支持自闭合标签
- 支持注释
- 支持插值表达式 `{{}}`
- 支持 `wx:if`、`wx:for`、`wx:for-item`、`wx:for-index`

**文件位置**：
- Flutter: `/packages/microapp-runtime/lib/src/rendering/wxml_parser.dart`
- iOS: `/packages/microapp-runtime-ios/Sources/Rendering/WxmlParser.swift`
- Android: `/packages/microapp-runtime-android/src/main/java/com/microapp/runtime/rendering/WxmlParser.kt`

### 2. 虚拟 DOM

**功能**：提供高效的 DOM 树表示和差异算法

```
旧树                          新树                          差异
┌───┐                        ┌───┐                        [替换: B]
│ A │                        │ A │
└─┬─┘                        └─┬─┘                        [属性: {class: "new"}]
  │                            │                          [子节点: [替换: C → D]]
┌─┴─┐                      ┌─┴─┐
│ B │                        │ B │
└─┬─┘                        └─┬─┘
  │                            │
┌─┴─┐                      ┌─┴─┐
│ C │                        │ D │
└───┘                        └───┘
```

**实现要点**：
- 节点类型：Element、Text、Interpolation
- Diff 算法：O(n) 时间复杂度
- 最小更新：只更新变化的部分
- Key 支持：优化列表渲染

**文件位置**：
- Flutter: `/packages/microapp-runtime/lib/src/rendering/virtual_dom.dart`
- iOS: `/packages/microapp-runtime-ios/Sources/Rendering/VirtualDOM.swift`
- Android: `/packages/microapp-runtime-android/src/main/java/com/microapp/runtime/rendering/VirtualDOM.kt`

### 3. 组件映射器

**功能**：将 WXML 标签映射为平台原生组件

| WXML 标签 | Flutter Widget | iOS UIKit | Android View |
|-----------|---------------|-----------|-------------|
| `<view>` | `Container` | `UIView` | `View` |
| `<text>` | `Text` | `UILabel` | `TextView` |
| `<button>` | `ElevatedButton` | `UIButton` | `Button` |
| `<input>` | `TextField` | `UITextField` | `EditText` |
| `<image>` | `Image` | `UIImageView` | `ImageView` |
| `<checkbox>` | `Checkbox` | `UISwitch` | `CheckBox` |
| `<switch>` | `Switch` | `UISwitch` | `Switch` |
| `<scroll-view>` | `SingleChildScrollView` | `UIScrollView` | `ScrollView` |
| `<swiper>` | `PageView` | `UIPageViewController` | `ViewPager` |

**文件位置**：
- Flutter: `/packages/microapp-runtime/lib/src/rendering/component_mapper.dart`
- iOS: `/packages/microapp-runtime-ios/Sources/Rendering/ComponentMapper.swift`
- Android: `/packages/microapp-runtime-android/src/main/java/com/microapp/runtime/rendering/ComponentMapper.kt`

### 4. WXSS 样式解析器

**功能**：解析 WXSS 样式并转换为平台布局

**支持的 CSS 属性**：
```css
/* 盒模型 */
width: 100px | 100rpx | 100%;
height: 100px;
margin: 10px;
padding: 10px;
border: 1px solid #ccc;
border-radius: 4px;

/* Flexbox */
display: flex;
flex-direction: row | column;
flex-wrap: wrap;
justify-content: flex-start | center | flex-end | space-between | space-around;
align-items: stretch | flex-start | center | flex-end;
flex: 1;

/* 文本 */
font-size: 14px;
font-weight: bold;
color: #333;
text-align: left | center | right;
line-height: 1.5;

/* 背景 */
background-color: #fff;
opacity: 0.5;
```

**rpx 单位转换**：
```dart
// Flutter
double rpxToPx(String value, double screenWidth) {
  if (value.endsWith('rpx')) {
    final number = double.parse(value.replaceAll('rpx', ''));
    return number * screenWidth / 750;
  }
  return double.parse(value.replaceAll('px', ''));
}

// iOS
CGFloat rpxToPx(CGFloat value, CGFloat screenWidth) {
  return value * screenWidth / 750.0;
}

// Android
float rpxToPx(String value, int screenWidth) {
  if (value.endsWith("rpx")) {
    float number = Float.parseFloat(value.replace("rpx", ""));
    return number * screenWidth / 750;
  }
  return Float.parseFloat(value.replace("px", ""));
}
```

**文件位置**：
- Flutter: `/packages/microapp-runtime/lib/src/rendering/style_parser.dart`
- iOS: `/packages/microapp-runtime-ios/Sources/Rendering/StyleParser.swift`
- Android: `/packages/microapp-runtime-android/src/main/java/com/microapp/runtime/rendering/StyleParser.kt`

### 5. 数据绑定

**功能**：实现响应式数据绑定

**支持表达式**：
```javascript
// 简单绑定
{{message}}

// 算术运算
{{a + b}}
{{a - b}}
{{a * b}}
{{a / b}}

// 比较运算
{{a > b}}
{{a < b}}
{{a >= b}}
{{a <= b}}

// 逻辑运算
{{!a}}
{{a && b}}
{{a || b}}

// 三元运算
{{a ? b : c}}

// 属性访问
{{obj.prop}}
{{arr[0]}}

// 字符串拼接
{{'Hello, ' + name}}
```

**实现流程**：
```
1. 解析表达式 {{expression}}
         ↓
2. 提取数据依赖 {a, b, c}
         ↓
3. 创建观察者
         ↓
4. 编译表达式为函数
         ↓
5. 执行并更新视图
```

**文件位置**：
- Flutter: `/packages/microapp-runtime/lib/src/rendering/data_binding.dart`
- iOS: `/packages/microapp-runtime-ios/Sources/Rendering/DataBinding.swift`
- Android: `/packages/microapp-runtime-android/src/main/java/com/microapp/runtime/rendering/DataBinding.kt`

### 6. 事件分发

**功能**：处理用户交互事件

**支持的事件类型**：
| WXML 事件 | 说明 | Flutter | iOS | Android |
|-----------|------|---------|-----|---------|
| `bindtap` | 点击 | `onTap` | `touchUpInside` | `setOnClickListener` |
| `bindlongpress` | 长按 | `onLongPress` | `longPress` | `setOnLongClickListener` |
| `bindinput` | 输入 | `onChanged` | `editingChanged` | `TextWatcher` |
| `bindchange` | 变更 | `onChanged` | `valueChanged` | `setOnCheckedChangeListener` |
| `bindfocus` | 聚焦 | `onFocusChanged` | `editingDidBegin` | `setOnFocusChangeListener` |
| `bindblur` | 失焦 | `onFocusChanged` | `editingDidEnd` | `setOnFocusChangeListener` |
| `touchstart` | 触摸开始 | `onPointerDown` | `touchBegan` | `ACTION_DOWN` |
| `touchmove` | 触摸移动 | `onPointerMove` | `touchMoved` | `ACTION_MOVE` |
| `touchend` | 触摸结束 | `onPointerUp` | `touchEnded` | `ACTION_UP` |

**事件对象**：
```javascript
{
  type: "tap",
  target: {
    id: "button",
    tagName: "view",
    dataset: { id: "123" }
  },
  currentTarget: {
    id: "button",
    tagName: "view",
    dataset: { id: "123" }
  },
  detail: { value: "..." },
  touches: [{ x: 0, y: 0 }],
  timeStamp: 1234567890
}
```

**文件位置**：
- Flutter: `/packages/microapp-runtime/lib/src/rendering/event_dispatcher.dart`
- iOS: `/packages/microapp-runtime-ios/Sources/Rendering/EventDispatcher.swift`
- Android: `/packages/microapp-runtime-android/src/main/java/com/microapp/runtime/rendering/EventDispatcher.kt`

### 7. API Bridge

**功能**：实现小程序 wx.* API

| API 模块 | 方法 | 说明 |
|----------|------|------|
| **存储** | `wx.setStorage` | 存储数据 |
| | `wx.getStorage` | 获取数据 |
| | `wx.removeStorage` | 删除数据 |
| | `wx.clearStorage` | 清空数据 |
| | `wx.getStorageInfo` | 获取存储信息 |
| **UI** | `wx.showToast` | 显示提示 |
| | `wx.showLoading` | 显示加载 |
| | `wx.hideLoading` | 隐藏加载 |
| | `wx.showModal` | 显示对话框 |
| | `wx.showActionSheet` | 显示操作菜单 |
| **导航** | `wx.navigateTo` | 跳转页面 |
| | `wx.navigateBack` | 返回页面 |
| | `wx.redirectTo` | 重定向 |
| | `wx.switchTab` | 切换 Tab |
| | `wx.reLaunch` | 重启小程序 |
| **网络** | `wx.request` | 发起请求 |
| | `wx.downloadFile` | 下载文件 |
| | `wx.uploadFile` | 上传文件 |
| **系统** | `wx.getSystemInfo` | 获取系统信息 |
| | `wx.getNetworkType` | 获取网络类型 |
| **设备** | `wx.vibrateShort` | 短震动 |
| | `wx.vibrateLong` | 长震动 |

**文件位置**：
- Flutter: `/packages/microapp-runtime/lib/src/api/`
- iOS: `/packages/microapp-runtime-ios/Sources/API/`
- Android: `/packages/microapp-runtime-android/src/main/java/com/microapp/runtime/api/`

### 8. JavaScript 引擎

**功能**：执行小程序 JavaScript 逻辑

**支持的引擎**：
| 平台 | 引擎 | 说明 |
|------|------|------|
| Flutter | QuickJS (WASM) | 跨平台、轻量级 |
| iOS | JavaScriptCore | 系统内置 |
| Android | V8 / Hermes | 高性能 |
| Web | 原生 JS | 浏览器环境 |

**集成方式**：
```dart
// Flutter + QuickJS
import 'package:quickjs/quickjs.dart';

class QuickJSEngine implements JSEngine {
  late final QuickJsRuntime _runtime;
  
  Future<void> init() async {
    _runtime = QuickJsRuntime();
    await _runtime.loadWasm();
  }
  
  Future<dynamic> execute(String code) async {
    return await _runtime.evaluate(code);
  }
}
```

**文件位置**：
- Flutter: `/packages/microapp-runtime/lib/src/engine/quickjs_engine.dart`
- iOS: `/packages/microapp-runtime-ios/Sources/Engine/JavaScriptCoreEngine.swift`
- Android: `/packages/microapp-runtime-android/src/main/java/com/microapp/runtime/engine/V8Engine.kt`

---

## 🚀 工作流程

### 1. 小程序启动流程

```
1. 用户打开小程序
         ↓
2. 下载小程序包（app.js, app.json, app.wxss, pages/）
         ↓
3. 初始化 JS 引擎
         ↓
4. 执行 app.js（App()）
         ↓
5. 加载首页（app.json 中的第一个 pages）
         ↓
6. 解析 app.wxss 和页面 WXSS
         ↓
7. 解析页面 WXML → AST
         ↓
8. 执行页面 JS（Page()）
         ↓
9. 初始化 Page data
         ↓
10. 构建虚拟 DOM
         ↓
11. 渲染到原生视图
         ↓
12. 页面 ready
```

### 2. 数据更新流程

```
1. 调用 setData({ key: value })
         ↓
2. 合并新旧数据
         ↓
3. 重新编译受影响的表达式
         ↓
4. Diff 虚拟 DOM
         ↓
5. 生成补丁列表
         ↓
6. 应用补丁到原生视图
         ↓
7. 触发页面重新渲染
```

### 3. 事件处理流程

```
1. 用户点击按钮
         ↓
2. 原生视图捕获触摸事件
         ↓
3. 转换为小程序事件对象
         ↓
4. 事件冒泡（可选）
         ↓
5. 从 Page 上下文中查找处理函数
         ↓
6. 执行 JS 函数
         ↓
7. 如有 setData，触发重新渲染
```

---

## 📊 性能优化

### 1. 虚拟 DOM Diff
- 使用 Key 优化列表 Diff
- 批量更新减少重绘
- 惰性渲染（懒加载）

### 2. 样式优化
- 样式复用（类名）
- CSS 规则合并
- 单位预计算

### 3. 内存优化
- 及时释放组件实例
- 避免内存泄漏
- 图片懒加载

### 4. 网络优化
- 请求合并
- 缓存策略
- 离线优先

---

## 🔒 安全机制

### 1. 沙箱隔离
- JS 运行在独立沙箱
- 禁止访问系统敏感 API
- 数据完全隔离

### 2. API 鉴权
- 接口调用权限控制
- 用户授权机制
- 操作日志记录

### 3. 内容安全
- 敏感词过滤
- XSS 防护
- 恶意代码检测

---

## 📱 平台适配

### iOS 14+
- Safe Area 处理
- 刘海屏适配
- Dark Mode 支持

### Android 7.0+
- 权限管理
- 后台限制
- 分屏模式

### Flutter 3.10+
- 多平台一致性
- Hot Reload 支持
- 性能监控

---

## 🧪 测试策略

### 1. 单元测试
- WXML 解析器测试
- 样式解析器测试
- 数据绑定测试

### 2. 集成测试
- API 桥接测试
- 事件分发测试
- 页面生命周期测试

### 3. 性能测试
- 渲染性能
- 内存占用
- 启动时间

### 4. 兼容性测试
- 各平台测试
- 各版本测试
- 不同屏幕尺寸测试

---

## 📚 相关文档

- [小程序 DSL 规范](../docs/mp-dsl-spec.md)
- [Todo 小程序示例](../examples/todo-app/README.md)
- [Flutter SDK 文档](../packages/sdk-flutter/README.md)
- [iOS SDK 文档](../packages/sdk-ios/README.md)
- [Android SDK 文档](../packages/sdk-android/README.md)

---

## 🎯 下一步计划

### Phase 1: 完善运行时
- [ ] 补充缺失的 WXML 组件
- [ ] 优化虚拟 DOM Diff 算法
- [ ] 添加更多 API 实现
- [ ] 性能调优

### Phase 2: 开发者工具
- [ ] CLI 命令行工具
- [ ] IDE 插件（VSCode, Android Studio, Xcode）
- [ ] 调试器
- [ ] 模拟器

### Phase 3: 服务端
- [ ] 小程序管理后台
- [ ] 包分发服务
- [ ] 数据统计服务
- [ ] 审核系统

### Phase 4: 生态建设
- [ ] 组件市场
- [ ] 模板市场
- [ ] 插件系统
- [ ] 社区建设

---

**让同一份小程序源码，运行在所有平台！** 🚀
