# MicroApp Runtime for Flutter

为 Flutter 实现的小程序运行时引擎，支持 WXML 渲染、JS 执行和完整的小程序功能。

## 核心特性

### 1. WXML 渲染引擎
- **完整的 WXML 解析**：支持标准 WXML 标签和自定义组件
- **模板支持**：支持 `<template>` 标签定义可复用模板
- **插值表达式**：支持 `{{expression}}` 数据绑定语法

### 2. 虚拟 DOM
- **高效的 DOM 差异算法**：最小化 UI 更新
- **灵活的节点操作**：支持动态添加、删除、修改节点
- **完整的状态管理**：支持 key、index 等属性追踪

### 3. 组件映射
- **30+ 内置组件**：覆盖 view、text、image、button、form 等常用组件
- **统一的组件接口**：简单的注册机制支持自定义组件
- **完整的属性映射**：WXML 属性到 Flutter Widget 的自动转换

### 4. WXSS 样式解析
- **完整的选择器支持**：支持类选择器、ID 选择器、标签选择器
- **Flexbox 布局**：完整的 `display: flex` 支持
- **单位转换**：支持 `rpx`、`px`、`vw`、`vh` 等单位

### 5. 数据绑定
- **双花括号语法**：`{{variable}}`、`{{a + b}}`
- **表达式支持**：算术、比较、逻辑、三元运算
- **双向绑定**：支持表单元素的双向数据绑定

### 6. 事件系统
- **完整的事件类型**：tap、longpress、touchstart、input、change 等
- **事件冒泡**：支持事件捕获和冒泡
- **统一的事件格式**：与小程序 API 完全兼容

## 项目结构

```
microapp-runtime/
├── lib/
│   ├── microapp_runtime.dart       # 入口文件
│   └── src/
│       ├── rendering/              # 渲染引擎
│       │   ├── wxml_parser.dart      # WXML 解析器
│       │   ├── virtual_dom.dart       # 虚拟 DOM
│       │   ├── component_mapper.dart  # 组件映射
│       │   ├── style_parser.dart      # WXSS 解析器
│       │   ├── data_binding.dart      # 数据绑定
│       │   └── event_dispatcher.dart  # 事件分发
│       ├── js_engine/              # JS 引擎
│       │   ├── js_engine.dart         # 引擎接口
│       │   └── quickjs_engine.dart     # QuickJS 实现
│       ├── api/                    # API 模块
│       │   ├── storage_api.dart      # 存储 API
│       │   ├── ui_api.dart           # UI API
│       │   ├── navigation_api.dart   # 导航 API
│       │   ├── network_api.dart      # 网络 API
│       │   └── system_api.dart       # 系统 API
│       └── runtime/                # 运行时
│           ├── app_context.dart       # App 上下文
│           ├── page_context.dart     # Page 上下文
│           └── component_context.dart # 组件上下文
└── pubspec.yaml
```

## 快速开始

### 安装

```yaml
dependencies:
  microapp_runtime: ^1.0.0
```

### 基本使用

```dart
import 'package:flutter/material.dart';
import 'package:microapp_runtime/microapp_runtime.dart';

// 1. 创建 App 上下文
final appContext = AppContext(
  id: 'my-app',
  config: {
    'pages': ['pages/index/index'],
    'window': {
      'navigationBarTitleText': 'My App',
    },
  },
);

// 2. 初始化
await appContext.initialize();

// 3. 创建页面上下文
final pageContext = PageContext(
  id: 'page-1',
  pagePath: 'pages/index/index',
  appContext: appContext,
);

// 4. 解析并渲染 WXML
await pageContext.initialize(
  wxml: '''
    <view class="container">
      <text>{{message}}</text>
      <button bindtap="onTap">点击</button>
    </view>
  ''',
  wxss: '''
    .container {
      padding: 20px;
      display: flex;
      flex-direction: column;
      align-items: center;
    }
  ''',
  js: '''
    Page({
      data: { message: 'Hello World' },
      onTap() {
        console.log('Button tapped');
      }
    });
  ''',
);

// 5. 访问页面 VDOM
final vdom = pageContext.parseWxml(wxml);
```

## API 参考

### WxmlParser

```dart
final parser = WxmlParser();

// 解析 WXML 字符串
final ast = parser.parse('<view><text>Hello</text></view>');

// 解析模板
final templates = parser.parseTemplates(wxmlString);
```

### VNode

```dart
// 创建元素节点
final element = VNode.element('view', attrs: {
  'class': 'container',
  'style': {'padding': '20px'},
}, children: []);

// 创建文本节点
final text = VNode.text('Hello World');

// 创建注释节点
final comment = VNode.comment('debug info');
```

### DataBinding

```dart
final binding = DataBinding(scope: {'name': 'World'});

// 评估表达式
final result = binding.evaluate('"Hello " + name');

// 格式化值
final formatted = binding.formatValue(123); // "123"
```

### EventDispatcher

```dart
final dispatcher = EventDispatcher();

// 注册事件
dispatcher.on('tap', (event) {
  print('Tapped: ${event.targetId}');
});

// 触发事件
dispatcher.dispatch(MpEvent.fromTap(
  targetId: 'button1',
  currentTargetId: 'button1',
));
```

### ComponentMapper

```dart
// 注册自定义组件
ComponentMapperRegistry.register('my-component', MyComponentMapper());

// 获取组件
final mapper = ComponentMapperRegistry.get('view');
if (mapper != null) {
  final widget = mapper.mapToWidget(node, context);
}
```

## 支持的组件

### 基础组件
- `view` - 视图容器
- `text` - 文本
- `icon` - 图标

### 表单组件
- `button` - 按钮
- `input` - 输入框
- `textarea` - 多行文本
- `checkbox` - 复选框
- `radio` - 单选框
- `switch` - 开关
- `slider` - 滑块
- `picker` - 选择器

### 容器组件
- `scroll-view` - 滚动视图
- `swiper` - 滑块视图
- `navigator` - 导航链接
- `block` - 块级容器

### 媒体组件
- `image` - 图片
- `video` - 视频
- `audio` - 音频
- `camera` - 相机
- `live-player` - 直播播放器

### 功能组件
- `canvas` - 画布
- `map` - 地图
- `web-view` - 网页视图
- `rich-text` - 富文本
- `progress` - 进度条

## 样式支持

### Flexbox

```css
.container {
  display: flex;
  flex-direction: row;
  justify-content: center;
  align-items: center;
  flex-wrap: wrap;
}
```

### 尺寸

```css
.box {
  width: 200px;
  height: 100px;
  min-width: 50px;
  max-width: 300px;
}
```

### 间距

```css
.box {
  padding: 10px;
  padding-top: 20px;
  margin: 5px 10px;
}
```

### 背景

```css
.box {
  background-color: #ffffff;
  border: 1px solid #ccc;
  border-radius: 8px;
}
```

## 数据绑定

### 简单绑定

```xml
<text>{{message}}</text>
```

### 表达式

```xml
<text>{{a + b}}</text>
<text>{{count > 10 ? 'large' : 'small'}}</text>
<text>{{arr[0]}}</text>
<text>{{obj.name}}</text>
```

### 条件渲染

```xml
<view wx:if="{{show}}">显示</view>
<view wx:elif="{{show2}}">显示2</view>
<view wx:else>默认</view>
```

### 列表渲染

```xml
<view wx:for="{{items}}" wx:for-item="item" wx:for-index="index">
  {{index}}: {{item}}
</view>
```

## 事件处理

### 绑定事件

```xml
<button bindtap="onTap">点击</button>
<button catchtap="onCatchTap">阻止冒泡</button>
<input bindinput="onInput" bindfocus="onFocus" bindblur="onBlur"/>
```

### 事件对象

```dart
Page({
  onTap(e) {
    console.log(e.type);      // 'tap'
    console.log(e.targetId);  // 目标节点 ID
    console.log(e.detail);    // 事件详情
  }
});
```

## 示例代码

### 创建完整页面

```dart
class MyPage extends StatefulWidget {
  @override
  _MyPageState createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  late PageContext _pageContext;
  
  @override
  void initState() {
    super.initState();
    _initPage();
  }
  
  Future<void> _initPage() async {
    final appContext = AppContext(id: 'app');
    await appContext.initialize();
    
    _pageContext = PageContext(
      id: 'page-1',
      pagePath: 'pages/index/index',
      appContext: appContext,
    );
    
    await _pageContext.initialize(
      wxml: '''
        <view class="container">
          <text class="title">{{title}}</text>
          <text class="subtitle">{{subtitle}}</text>
          <button bindtap="onTap">点击我</button>
        </view>
      ''',
      wxss: '''
        .container {
          display: flex;
          flex-direction: column;
          align-items: center;
          padding: 20px;
        }
        .title {
          font-size: 24px;
          font-weight: bold;
          margin: 10px 0;
        }
        .subtitle {
          font-size: 14px;
          color: #666;
          margin-bottom: 20px;
        }
      ''',
      js: '''
        Page({
          data: {
            title: 'MicroApp',
            subtitle: '小程序运行时'
          },
          onTap() {
            this.setData({ title: 'Tapped!' });
          }
        });
      ''',
    );
    
    setState(() {});
  }
  
  @override
  Widget build(BuildContext context) {
    if (_pageContext.currentVDom == null) {
      return CircularProgressIndicator();
    }
    
    return _buildWidget(_pageContext.currentVDom!);
  }
  
  Widget _buildWidget(VNode node) {
    final mapper = ComponentMapperRegistry.get(node.tag);
    if (mapper != null) {
      return mapper.mapToWidget(node, context,
        pageData: _pageContext.data,
        onEvent: (handler, event) {
          _pageContext.callMethod(handler, [event]);
        },
      );
    }
    return Container(children: []);
  }
}
```

## 许可证

MIT License
