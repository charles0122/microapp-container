# MicroApp 小程序 DSL 技术规范

## 概述

本文档定义了 MicroApp 小程序 DSL（Domain Specific Language）的完整技术规范，涵盖 WXML 标记语言、WXSS 样式表、JavaScript API、JSON 配置规范、组件规范、数据绑定规范以及 WXS 脚本规范。本规范基于微信小程序 DSL 设计，旨在为跨平台小程序运行时提供统一的技术标准。

---

## 目录

1. [WXML 规范（微信小程序标记语言）](#1-wxml-规范微信小程序标记语言)
2. [WXSS 规范（微信样式表）](#2-wxss-规范微信样式表)
3. [JavaScript API 规范](#3-javascript-api-规范)
4. [文件结构规范](#4-文件结构规范)
5. [JSON 配置规范](#5-json-配置规范)
6. [组件规范](#6-组件规范)
7. [数据绑定规范](#7-数据绑定规范)
8. [WXS 脚本规范](#8-wxs-脚本规范)

---

## 1. WXML 规范（微信小程序标记语言）

WXML（WeiXin Markup Language）是小程序的核心标记语言，用于描述页面结构。它支持数据绑定、列表渲染、条件渲染、模板引用等高级特性。

### 1.1 支持的标签

#### 基础组件

| 标签 | 说明 | HTML 对应 |
|------|------|-----------|
| `<view>` | 视图容器 | `<div>` |
| `<text>` | 文本 | `<span>` / `<p>` |
| `<image>` | 图片 | `<img>` |
| `<button>` | 按钮 | `<button>` |
| `<input>` | 输入框 | `<input>` |
| `<textarea>` | 多行输入框 | `<textarea>` |
| `<scroll-view>` | 可滚动视图容器 | 无对应 |
| `<swiper>` | 轮播容器 | 无对应 |
| `<swiper-item>` | 轮播项 | 无对应 |
| `<icon>` | 图标 | 无对应 |
| `<progress>` | 进度条 | 无对应 |
| `<rich-text>` | 富文本 | 无对应 |

#### 表单组件

| 标签 | 说明 |
|------|------|
| `<checkbox>` | 复选框 |
| `<radio>` | 单选框 |
| `<switch>` | 开关 |
| `<slider>` | 滑动条 |
| `<picker>` | 选择器 |

#### 导航组件

| 标签 | 说明 |
|------|------|
| `<navigator>` | 链接/导航 |

#### 媒体组件

| 标签 | 说明 |
|------|------|
| `<video>` | 视频 |
| `<audio>` | 音频 |
| `<camera>` | 相机 |
| `<live-player>` | 直播播放 |

#### 地图组件

| 标签 | 说明 |
|------|------|
| `<map>` | 地图 |

### 1.2 标签属性

所有 WXML 标签支持以下通用属性：

```xml
<view 
  id="container"                      <!-- 元素唯一 ID -->
  class="container"                   <!-- CSS 类名，多个类用空格分隔 -->
  style="color:red;font-size:12px"    <!-- 内联样式 -->
  hidden="{{false}}"                  <!-- 条件隐藏，值为布尔值 -->
  hover-class="hover"                 <!-- 点击态时添加的类名 -->
  hover-start-time="50"               <!-- 按住多久（毫秒）后触发点击态 -->
  hover-stay-time="400"               <!-- 点击态持续时间（毫秒） -->
  hover-stop-propagation="false"       <!-- 是否阻止冒泡 -->
  data-user-id="123"                  <!-- 自定义数据属性，dataset 获取 -->
>
  <text>{{message}}</text>
</view>
```

### 1.3 模板语法

#### 条件渲染

使用 `wx:if`、`wx:elif`、`wx:else` 进行条件渲染：

```xml
<!-- 单条件 -->
<view wx:if="{{condition}}">内容1</view>

<!-- 多条件 -->
<view wx:if="{{condition}}">内容1</view>
<view wx:elif="{{condition2}}">内容2</view>
<view wx:else>内容3</view>
```

#### 列表渲染

使用 `wx:for` 进行列表渲染：

```xml
<!-- 默认 item 和 index -->
<view wx:for="{{array}}">
  {{index}}: {{item.name}}
</view>

<!-- 自定义 item 和 index 名称 -->
<view wx:for="{{array}}" wx:for-item="item" wx:for-index="index" wx:key="id">
  {{index}}: {{item.name}}
</view>
```

**wx:key 属性说明：**

| 值 | 说明 |
|----|------|
| `*this` | 循环项为简单类型（字符串、数字） |
| `id` | 使用对象中 id 属性作为唯一标识 |
| `id *this` | 结合两种方式 |

#### 模板引用

**定义模板：**

```xml
<template name="userCard">
  <view>{{name}}</view>
  <text>{{age}}</text>
</template>
```

**使用模板：**

```xml
<!-- 传入数据 -->
<template is="userCard" data="{{...user}}"/>

<!-- 或分别传入 -->
<template is="userCard" data="{{name: user.name, age: user.age}}"/>
```

#### 文件引用

**import 引入（只引入目标文件的 template）：**

```xml
<import src="./header.wxml"/>
<template is="header"/>
```

**include 引入（引入除 template 和 wxs 外的所有内容）：**

```xml
<include src="./footer.wxml"/>
```

---

## 2. WXSS 规范（微信样式表）

WXSS（WeiXin Style Sheets）是小程序的样式表语言，支持大部分 CSS 特性，并引入了响应式单位 rpx。

### 2.1 支持的选择器

#### 基础选择器

| 选择器 | 示例 | 说明 |
|--------|------|------|
| 标签选择器 | `view { }` | 选择所有 view 元素 |
| ID 选择器 | `#container { }` | 选择 id="container" 的元素 |
| 类选择器 | `.title { }` | 选择所有 class="title" 的元素 |
| 多类选择器 | `.class1.class2 { }` | 同时拥有这两个类的元素 |
| 后代选择器 | `.parent .child { }` | 父元素下的所有后代 |
| 群组选择器 | `.a, .b { }` | 同时选择多个选择器 |

#### 伪类

| 伪类 | 示例 | 说明 |
|------|------|------|
| :active | `.btn:active { }` | 点击激活状态 |
| ::after | `.clear::after { }` | 元素之后插入内容 |
| ::before | `.quote::before { }` | 元素之前插入内容 |

#### 不支持的选择器

```css
* { }                    /* 通配符选择器不支持 */
:nth-child(n) { }       /* 复杂伪类不支持 */
:first-child { }        /* 复杂伪类不支持 */
```

### 2.2 支持的属性

#### 盒模型

```css
width: 100px;
height: 100rpx;           /* 支持 rpx 响应式单位 */
margin: 10px;
margin: 10px 20px;
margin: 10px 20px 10px 20px;
padding: 10px;
border: 1px solid #ccc;
border-width: 1px;
border-color: #ccc;
border-style: solid;
```

#### 布局

```css
display: flex;             /* 弹性盒模型 */
display: block;            /* 块级元素 */
display: inline-block;     /* 行内块元素 */

/* Flex 容器属性 */
flex-direction: row | column | row-reverse | column-reverse;
flex-wrap: nowrap | wrap | wrap-reverse;
justify-content: flex-start | center | flex-end | space-between | space-around | space-evenly;
align-items: flex-start | center | flex-end | stretch | baseline;
align-content: flex-start | center | flex-end | space-between | space-around | stretch;
flex: 1;                   /*  flex-grow: 1 */

/* Flex 项目属性 */
align-self: auto | flex-start | center | flex-end | stretch;
order: 0 | 1 | -1;         /* 排序 */
```

#### 定位

```css
position: relative | absolute | fixed;
left: 10px;
right: 10px;
top: 10px;
bottom: 10px;
```

#### 文本

```css
font-size: 14px;
font-weight: normal | bold | 100-900;
font-style: normal | italic;
color: #333 | red | rgb(255,0,0) | rgba(255,0,0,0.5);
text-align: left | center | right;
line-height: 1.5 | 20px;
text-decoration: none | underline | line-through;
overflow: hidden;
text-overflow: ellipsis;
white-space: nowrap;
```

#### 背景

```css
background-color: #fff;
background-image: url(/images/bg.png);
background-size: cover | contain | 100px 100px;
background-position: center | top | bottom;
background-repeat: no-repeat | repeat | repeat-x | repeat-y;
```

#### 其他

```css
opacity: 0.5;
border-radius: 4px;
overflow: hidden;
visibility: visible | hidden;
z-index: 1;
transition: all 0.3s ease;
transform: rotate(45deg) scale(1.2);
```

### 2.3 rpx 单位说明

rpx（responsive pixel）是微信小程序推出的响应式长度单位，可以根据屏幕宽度进行自适应计算。

**核心规则：**

```css
/* 750rpx = 屏幕宽度（通常为 750px） */

/* 设计稿宽度 750px 时的换算： */
/* 设计稿 375px  → 750rpx */
/* 设计稿 187.5px → 375rpx */
/* 设计稿 100px  → 200rpx */

/* 推荐用法 */
.container {
  width: 750rpx;     /* 始终占满屏幕宽度 */
  padding: 20rpx;    /* 响应式内边距 */
}
```

### 2.4 样式导入

```css
/* 导入其他样式文件 */
@import "./common.wxss";
@import "./variables.wxss";

/* app.wxss 是全局样式，会作用于所有页面 */
```

---

## 3. JavaScript API 规范

小程序提供了丰富的 JavaScript API，封装了原生能力，包括存储、网络、UI、设备等功能。

### 3.1 App() - 应用实例

App() 函数用于注册小程序应用实例，必须在 app.js 中调用，且只能调用一次。

```javascript
// app.js
App({
  // 小程序初始化时触发（全局只触发一次）
  onLaunch(options) {
    console.log('App launched', options);
    // options.scene        场景值
    // options.query        启动参数
    // options.path         启动路径
    // options.shareTicket  转发 ticket
  },

  // 小程序显示时触发
  onShow(options) {
    console.log('App shown', options);
  },

  // 小程序隐藏时触发
  onHide() {
    console.log('App hidden');
  },

  // 小程序发生错误时触发
  onError(error) {
    console.error('App error:', error);
  },

  // 全局数据对象
  globalData: {
    userInfo: null,
    apiBase: 'https://api.example.com'
  }
});

// 获取 app 实例
const app = getApp();
console.log(app.globalData);
```

### 3.2 Page() - 页面实例

Page() 函数用于注册页面实例，必须在页面 JS 文件中调用。

```javascript
// pages/index/index.js
Page({
  // 页面的初始数据
  data: {
    message: 'Hello World',
    todos: [],
    inputValue: ''
  },

  // 页面加载时触发（只触发一次）
  onLoad(options) {
    console.log('Page loaded with options:', options);
    this.loadTodos();
  },

  // 页面首次渲染完成后触发
  onReady() {
    console.log('Page ready');
  },

  // 页面显示时触发
  onShow() {
    console.log('Page shown');
  },

  // 页面隐藏时触发
  onHide() {
    console.log('Page hidden');
  },

  // 页面卸载时触发（如 redirectTo 或 navigateBack）
  onUnload() {
    console.log('Page unloaded');
  },

  // 下拉刷新时触发
  onPullDownRefresh() {
    console.log('Pull down refresh');
    wx.stopPullDownRefresh();
  },

  // 上拉触底时触发
  onReachBottom() {
    console.log('Reach bottom');
  },

  // 页面滚动时触发
  onPageScroll(options) {
    console.log('Page scroll', options.scrollTop);
  },

  // 转发时触发
  onShareAppMessage(options) {
    return {
      title: '转发标题',
      path: '/pages/index/index',
      imageUrl: '/images/share.png'
    };
  },

  // 自定义方法
  loadTodos() {
    wx.getStorage({
      key: 'todos',
      success: (res) => {
        this.setData({ todos: res.data || [] });
      }
    });
  },

  onInput(e) {
    this.setData({ inputValue: e.detail.value });
  },

  onAddTodo() {
    const { todos, inputValue } = this.data;
    if (!inputValue.trim()) return;

    const newTodos = [{
      id: Date.now().toString(),
      title: inputValue,
      completed: false
    }, ...todos];

    this.setData({ todos: newTodos, inputValue: '' });
    wx.setStorage({ key: 'todos', data: newTodos });
  },

  onToggle(e) {
    const id = e.currentTarget.dataset.id;
    const todos = this.data.todos.map(t =>
      t.id === id ? { ...t, completed: !t.completed } : t
    );
    this.setData({ todos });
    wx.setStorage({ key: 'todos', data: todos });
  },

  onDelete(e) {
    const id = e.currentTarget.dataset.id;
    const todos = this.data.todos.filter(t => t.id !== id);
    this.setData({ todos });
    wx.setStorage({ key: 'todos', data: todos });
  }
});
```

### 3.3 Component() - 自定义组件

Component() 函数用于注册自定义组件，组件拥有自己的属性、方法和生命周期。

```javascript
// components/todo-item/todo-item.js
Component({
  // 组件的属性
  properties: {
    todo: {
      type: Object,
      value: {}
    },
    // 简写方式
    title: String,
    completed: {
      type: Boolean,
      value: false
    }
  },

  // 组件的初始数据
  data: {
    localCompleted: false
  },

  // 组件的方法
  methods: {
    onTap() {
      this.triggerEvent('toggle', { id: this.properties.todo.id });
    },

    onDelete() {
      this.triggerEvent('delete', { id: this.properties.todo.id });
    }
  },

  // 组件生命周期
  lifetimes: {
    created() {
      console.log('Component created');
    },
    attached() {
      console.log('Component attached');
    },
    ready() {
      console.log('Component ready');
    },
    detached() {
      console.log('Component detached');
    }
  },

  // 所在页面的生命周期
  pageLifetimes: {
    show() {
      console.log('Page show');
    },
    hide() {
      console.log('Page hide');
    }
  }
});
```

### 3.4 wx.* API 列表

#### 存储 API

| API | 说明 |
|-----|------|
| `wx.setStorage(options)` | 异步存储数据到本地 |
| `wx.getStorage(options)` | 异步获取本地数据 |
| `wx.removeStorage(options)` | 异步移除本地数据 |
| `wx.clearStorage()` | 异步清除本地数据 |
| `wx.getStorageInfo(options)` | 异步获取 Storage 信息 |
| `wx.getStorageSync(key)` | 同步获取本地数据 |
| `wx.setStorageSync(key, data)` | 同步存储数据 |

```javascript
// 异步方式
wx.setStorage({
  key: 'todos',
  data: [{ id: 1, title: '待办事项' }],
  success() {
    console.log('Storage saved');
  }
});

wx.getStorage({
  key: 'todos',
  success(res) {
    console.log('Data:', res.data);
  }
});

// 同步方式
try {
  wx.setStorageSync('todos', [{ id: 1, title: '待办事项' }]);
  const data = wx.getStorageSync('todos');
  console.log('Data:', data);
} catch (e) {
  console.error('Storage error:', e);
}
```

#### UI API

| API | 说明 |
|-----|------|
| `wx.showToast(options)` | 显示消息提示框 |
| `wx.hideToast()` | 隐藏消息提示框 |
| `wx.showLoading(options)` | 显示 loading 提示框 |
| `wx.hideLoading()` | 隐藏 loading 提示框 |
| `wx.showModal(options)` | 显示模态对话框 |
| `wx.showActionSheet(options)` | 显示操作菜单 |

```javascript
// Toast
wx.showToast({
  title: '成功',
  icon: 'success',
  duration: 2000,
  mask: true
});

// Loading
wx.showLoading({
  title: '加载中',
  mask: true
});
setTimeout(() => wx.hideLoading(), 2000);

// Modal
wx.showModal({
  title: '提示',
  content: '确定要删除吗？',
  showCancel: true,
  cancelText: '取消',
  confirmText: '确定',
  success(res) {
    if (res.confirm) {
      console.log('用户点击确定');
    } else if (res.cancel) {
      console.log('用户点击取消');
    }
  }
});

// ActionSheet
wx.showActionSheet({
  itemList: ['选项1', '选项2', '选项3'],
  success(res) {
    console.log('选择:', res.tapIndex);
  }
});

// 导航栏
wx.setNavigationBarTitle({ title: '新标题' });
wx.showNavigationBarLoading();
wx.hideNavigationBarLoading();
```

#### 导航 API

| API | 说明 |
|-----|------|
| `wx.navigateTo(options)` | 保留当前页面，跳转到新页面（最多 10 层） |
| `wx.redirectTo(options)` | 关闭当前页面，跳转到新页面 |
| `wx.switchTab(options)` | 跳转到 tabBar 页面 |
| `wx.reLaunch(options)` | 关闭所有页面，跳转到应用内页面 |
| `wx.navigateBack(options)` | 关闭当前页面，返回上一页面 |

```javascript
// 跳转到普通页面（保留当前页）
wx.navigateTo({
  url: '/pages/detail/detail?id=123',
  success() {
    console.log('Navigate success');
  }
});

// 跳转到详情页
wx.navigateTo({
  url: '/pages/detail/detail?id=' + id
});

// 关闭当前页跳转
wx.redirectTo({
  url: '/pages/index/index'
});

// 跳转到 tabBar 页
wx.switchTab({
  url: '/pages/index/index'
});

// 返回上一页
wx.navigateBack({
  delta: 1  // 返回的页数
});

// 关闭所有页面跳转
wx.reLaunch({
  url: '/pages/index/index'
});
```

#### 网络 API

| API | 说明 |
|-----|------|
| `wx.request(options)` | 发起 HTTPS 请求 |
| `wx.downloadFile(options)` | 下载文件 |
| `wx.uploadFile(options)` | 上传文件 |

```javascript
// 发起请求
wx.request({
  url: 'https://api.example.com/data',
  method: 'GET',
  data: {
    page: 1,
    pageSize: 10
  },
  header: {
    'content-type': 'application/json',
    'Authorization': 'Bearer token'
  },
  success(res) {
    console.log('Status:', res.statusCode);
    console.log('Data:', res.data);
    console.log('Headers:', res.header);
  },
  fail(err) {
    console.error('Request failed:', err);
  },
  complete() {
    console.log('Request complete');
  }
});

// POST 请求
wx.request({
  url: 'https://api.example.com/create',
  method: 'POST',
  data: {
    title: '新待办',
    completed: false
  },
  success(res) {
    console.log('Created:', res.data);
  }
});

// 下载文件
wx.downloadFile({
  url: 'https://example.com/audio.mp3',
  success(res) {
    console.log('File path:', res.tempFilePath);
  }
});

// 上传文件
wx.uploadFile({
  url: 'https://api.example.com/upload',
  filePath: res.tempFilePath,
  name: 'file',
  formData: {
    type: 'audio'
  },
  success(res) {
    console.log('Uploaded:', res.data);
  }
});
```

#### 系统 API

| API | 说明 |
|-----|------|
| `wx.getSystemInfo(options)` | 获取系统信息 |
| `wx.getSystemInfoSync()` | 同步获取系统信息 |
| `wx.getNetworkType(options)` | 获取网络类型 |
| `wx.onNetworkStatusChange(callback)` | 监听网络变化 |

```javascript
// 异步获取系统信息
wx.getSystemInfo({
  success(res) {
    console.log('Brand:', res.brand);           // 手机品牌
    console.log('Model:', res.model);           // 手机型号
    console.log('System:', res.system);         // 操作系统版本
    console.log('Version:', res.version);      // 微信版本
    console.log('Platform:', res.platform);    // 平台
    console.log('Screen:', res.screenWidth, res.screenHeight);
    console.log('StatusBar:', res.statusBarHeight);
    console.log('Language:', res.language);
    console.log('PixelRatio:', res.pixelRatio);
    console.log('SDKVersion:', res.SDKVersion);
  }
});

// 同步获取
const info = wx.getSystemInfoSync();
console.log(info.screenWidth, info.screenHeight);

// 获取网络类型
wx.getNetworkType({
  success(res) {
    console.log('Network:', res.networkType);  // wifi, 2g, 3g, 4g, 5g, none
  }
});

// 监听网络变化
wx.onNetworkStatusChange((res) => {
  console.log('Connected:', res.isConnected);
  console.log('Type:', res.networkType);
});
```

#### 设备 API

| API | 说明 |
|-----|------|
| `wx.vibrateShort(options)` | 短震动（约 15ms） |
| `wx.vibrateLong(options)` | 长震动（约 400ms） |
| `wx.makePhoneCall(options)` | 拨打电话 |

```javascript
// 短震动
wx.vibrateShort({
  success() {
    console.log('Vibrate short');
  }
});

// 长震动
wx.vibrateLong({
  success() {
    console.log('Vibrate long');
  }
});

// 拨打电话
wx.makePhoneCall({
  phoneNumber: '13800138000'
});
```

#### 交互 API

| API | 说明 |
|-----|------|
| `wx.pageScrollTo(options)` | 滚动页面到指定位置 |
| `wx.createSelectorQuery()` | 查询节点信息 |
| `wx.createIntersectionObserver()` | 创建交叉观察器 |

```javascript
// 滚动到页面顶部
wx.pageScrollTo({
  scrollTop: 0,
  duration: 300
});

// 获取节点信息
const query = wx.createSelectorQuery();
query.select('#container').boundingClientRect();
query.select('#item').boundingClientRect();
query.exec((res) => {
  console.log('Container:', res[0]);
  console.log('Item:', res[1]);
});

// 创建交叉观察器
const observer = wx.createIntersectionObserver();
observer.relativeTo('.scroll-view').relativeToViewport({ bottom: 100 });
observer.observe('#target', (res) => {
  console.log('Intersecting:', res.intersectionRatio);
});
```

---

## 4. 文件结构规范

小程序项目遵循标准的目录结构，文件和目录命名具有特定含义。

### 4.1 目录结构

```
├── app.js              # 应用入口，全局逻辑
├── app.json            # 应用配置，全局配置
├── app.wxss            # 全局样式，所有页面共享
├── appConfig.json      # MicroApp 扩展配置
│
├── pages/              # 页面目录
│   ├── index/          # 首页页面
│   │   ├── index.js    # 页面逻辑
│   │   ├── index.wxml  # 页面结构
│   │   ├── index.wxss  # 页面样式
│   │   └── index.json  # 页面配置
│   │
│   ├── logs/           # 日志页面
│   │   ├── logs.js
│   │   ├── logs.wxml
│   │   ├── logs.wxss
│   │   └── logs.json
│   │
│   └── .../            # 其他页面
│
├── components/         # 自定义组件目录
│   ├── todo-item/      # 待办项组件
│   │   ├── todo-item.js
│   │   ├── todo-item.wxml
│   │   ├── todo-item.wxss
│   │   └── todo-item.json
│   │
│   └── .../            # 其他组件
│
├── utils/              # 工具函数目录
│   ├── request.js      # 网络请求封装
│   ├── storage.js      # 存储封装
│   └── util.js         # 通用工具
│
├── static/              # 静态资源目录（图片、视频等）
│   ├── images/         # 图片资源
│   ├── audio/          # 音频资源
│   └── fonts/          # 字体资源
│
└── sitemap.json         # 站点地图配置
```

### 4.2 文件命名规则

| 文件类型 | 命名规则 | 示例 |
|----------|----------|------|
| 页面目录 | 小写字母 | `pages/index/` |
| 页面文件 | 与目录同名 | `pages/index/index.js` |
| 组件目录 | 小写字母或 kebab-case | `components/todo-item/` |
| 组件文件 | 与目录同名 | `components/todo-item/todo-item.js` |
| 工具文件 | 小写字母 | `utils/request.js` |
| 样式文件 | 与对应 JS/WXML 同名 | `index.wxss` |

### 4.3 路径规范

```javascript
// 绝对路径（推荐）
/pages/index/index
/components/todo-item/todo-item
/utils/request

// 相对路径
./../../utils/util
../components/header/header

// 静态资源路径
/images/avatar.png
/static/audio/bg.mp3
```

---

## 5. JSON 配置规范

小程序使用 JSON 文件进行配置，包括应用配置和页面配置。

### 5.1 app.json - 应用配置

应用配置文件，定义小程序的全局配置和 tabBar 配置。

```json
{
  "pages": [
    "pages/index/index",
    "pages/logs/logs",
    "pages/profile/index",
    "pages/detail/detail"
  ],

  "window": {
    "navigationBarBackgroundColor": "#ffffff",
    "navigationBarTextStyle": "black",
    "navigationBarTitleText": "待办清单",
    "navigationStyle": "custom",
    "backgroundColor": "#f8f8f8",
    "backgroundTextStyle": "dark",
    "backgroundColorTop": "#eeeeee",
    "backgroundColorBottom": "#eeeeee",
    "enablePullDownRefresh": false,
    "onReachBottomDistance": 50
  },

  "tabBar": {
    "color": "#999999",
    "selectedColor": "#1890ff",
    "backgroundColor": "#ffffff",
    "borderStyle": "black",
    "list": [
      {
        "pagePath": "pages/index/index",
        "text": "首页",
        "iconPath": "assets/tab_home.png",
        "selectedIconPath": "assets/tab_home_active.png"
      },
      {
        "pagePath": "pages/profile/index",
        "text": "我的",
        "iconPath": "assets/tab_profile.png",
        "selectedIconPath": "assets/tab_profile_active.png"
      }
    ]
  },

  "permission": {
    "desc": "获取您的昵称、头像等信息"
  },

  "requiredBackgroundModes": ["audio"],

  "networkTimeout": {
    "request": 10000,
    "downloadFile": 10000
  },

  "style": "v2",

  "sitemapLocation": "sitemap.json",

  "usingComponents": {
    "todo-item": "/components/todo-item/todo-item"
  }
}
```

**window 配置项说明：**

| 属性 | 类型 | 说明 |
|------|------|------|
| navigationBarBackgroundColor | HexColor | 导航栏背景色 |
| navigationBarTextStyle | black/white | 导航栏标题颜色 |
| navigationBarTitleText | String | 导航栏标题文字 |
| navigationStyle | default/custom | 导航栏样式 |
| backgroundColor | HexColor | 窗口背景色 |
| backgroundTextStyle | dark/light | 下拉 loading 的样式 |
| enablePullDownRefresh | Boolean | 是否开启下拉刷新 |
| onReachBottomDistance | Number | 页面上拉触底距离（px） |

**tabBar 配置项说明：**

| 属性 | 类型 | 说明 |
|------|------|------|
| color | HexColor | 标签文字默认颜色 |
| selectedColor | HexColor | 选中标签颜色 |
| backgroundColor | HexColor | 标签栏背景色 |
| borderStyle | black/white | 标签栏上边框颜色 |
| list | Array | 标签配置列表（2-5 个） |

### 5.2 page.json - 页面配置

页面配置文件，用于覆盖 app.json 中的 window 配置。

```json
{
  "navigationBarTitleText": "待办清单详情",
  "navigationBarBackgroundColor": "#ffffff",
  "navigationBarTextStyle": "black",
  "navigationStyle": "default",
  "backgroundColor": "#f8f8f8",
  "backgroundTextStyle": "dark",
  "enablePullDownRefresh": true,
  "onReachBottomDistance": 100,
  "disableScroll": false,
  "pageOrientation": "portrait"
}
```

### 5.3 组件配置

组件配置文件（`component-name.json`）：

```json
{
  "component": true,
  "usingComponents": {
    "custom-icon": "/components/icon/icon"
  },
  "style": "v2"
}
```

### 5.4 sitemap.json - 站点地图

```json
{
  "desc": "关于本文件的更多信息，请参考文档 https://developers.weixin.qq.com/miniprogram/dev/apisitemap.html",
  "rules": [
    {
      "action": "allow",
      "page": "*"
    },
    {
      "action": "disallow",
      "page": "pages/detail/detail"
    }
  ]
}
```

---

## 6. 组件规范

### 6.1 内置组件属性

#### 所有组件通用属性

| 属性 | 类型 | 说明 |
|------|------|------|
| id | String | 组件唯一标识 |
| class | String | 样式类名 |
| style | String | 内联样式 |
| hidden | Boolean | 是否隐藏 |
| data-* | Any | 自定义数据属性，通过 `event.target.dataset` 或 `event.currentTarget.dataset` 获取 |

#### 触摸事件属性

| 属性 | 说明 |
|------|------|
| bindtap | 点击事件 |
| bindlongpress | 长按事件 |
| bindtouchstart | 触摸开始 |
| bindtouchmove | 触摸移动 |
| bindtouchend | 触摸结束 |
| bindtouchcancel | 触摸被打断（如来电、弹窗） |
| catchtap | 阻止冒泡的点击事件 |
| catchlongpress | 阻止冒泡的长按事件 |

#### 表单事件属性

| 属性 | 说明 |
|------|------|
| bindinput | 输入事件 |
| bindchange | 变更事件（checkbox/radio/switch/picker） |
| bindfocus | 聚焦事件 |
| bindblur | 失焦事件 |
| bindconfirm | 确认事件（input/textarea） |

### 6.2 事件对象

事件回调函数接收的事件对象：

```javascript
{
  type: 'tap',              // 事件类型
  timeStamp: 1234,          // 事件生成时间戳
  target: {
    id: 'button',           // 触发事件的组件 id
    dataset: {              // 触发事件组件的自定义数据
      userId: '123',
      action: 'delete'
    },
    offsetTop: 0,          // 元素上边缘到坐标原点的距离
    offsetLeft: 0
  },
  currentTarget: {          // 事件绑定的当前组件
    id: 'container',
    dataset: {}
  },
  detail: {                 // 额外信息
    value: 'input value',   // input/textarea 的值
    checked: true,          // checkbox/radio/switch 的选中状态
    key: 'name'            // picker 的选中项
  },
  touches: [{               // 触摸点信息
    identifier: 0,          // 触摸点 ID
    pageX: 100,            // 触摸点 X 坐标
    pageY: 100,            // 触摸点 Y 坐标
    clientX: 100,          // 触摸点相对屏幕区域左上角 X 坐标
    clientY: 100           // 触摸点相对屏幕区域左上角 Y 坐标
  }]
}
```

### 6.3 常用内置组件

#### view 组件

```xml
<view 
  hover-class="hover"
  hover-start-time="50"
  hover-stay-time="400"
  hover-stop-propagation="false"
>
  内容
</view>
```

#### button 组件

```xml
<button 
  size="default|mini"
  type="primary|default|warn"
  plain="false"
  disabled="false"
  loading="false"
  form-type="submit|reset"
  open-type="contact|share|getPhoneNumber|getUserInfo|launchApp|openSetting|feedback"
  bindtap="onTap"
>
  按钮文字
</button>
```

#### input 组件

```xml
<input 
  type="text|number|idcard|digit"
  value="{{inputValue}}"
  placeholder="请输入"
  disabled="{{false}}"
  maxlength="140"
  focus="{{false}}"
  bindinput="onInput"
  bindfocus="onFocus"
  bindblur="onBlur"
  bindconfirm="onConfirm"
/>
```

#### scroll-view 组件

```xml
<scroll-view 
  scroll-x="{{false}}"
  scroll-y="{{true}}"
  upper-threshold="50"
  lower-threshold="50"
  scroll-top="{{scrollTop}}"
  scroll-left="{{scrollLeft}}"
  scroll-into-view="{{scrollIntoViewId}}"
  scroll-with-animation="{{false}}"
  enable-back-to-top="{{false}}"
  bindscrolltoupper="onScrollToUpper"
  bindscrolltolower="onScrollToLower"
  bindscroll="onScroll"
>
  可滚动内容
</scroll-view>
```

#### swiper 组件

```xml
<swiper 
  indicator-dots="{{true}}"
  indicator-color="rgba(0,0,0,.3)"
  indicator-active-color="#ffffff"
  autoplay="{{true}}"
  current="{{current}}"
  interval="5000"
  duration="500"
  circular="{{false}}"
  vertical="{{false}}"
  bindchange="onSwiperChange"
>
  <swiper-item item-id="">
    <image src="/images/banner1.jpg" mode="widthFix"/>
  </swiper-item>
  <swiper-item>
    <image src="/images/banner2.jpg" mode="widthFix"/>
  </swiper-item>
</swiper>
```

---

## 7. 数据绑定规范

### 7.1 数据绑定基础

WXML 中的动态数据均来自对应 Page 或 Component 的 `data` 对象。

```javascript
Page({
  data: {
    message: 'Hello World',
    count: 0,
    user: {
      name: '张三',
      age: 25
    }
  }
});
```

```xml
<!-- 简单绑定 -->
<text>{{message}}</text>          <!-- 输出: Hello World -->
<text>{{count + 1}}</text>        <!-- 输出: 1 -->
<text>{{user.name}}</text>        <!-- 输出: 张三 -->
```

### 7.2 运算绑定

```xml
<!-- 算术运算 -->
<text>{{a + b}}</text>            <!-- 加减乘除 -->

<!-- 三元运算 -->
<text>{{condition ? 'yes' : 'no'}}</text>

<!-- 字符串拼接 -->
<text>{{message + ' world'}}</text>

<!-- 逻辑判断 -->
<view wx:if="{{count > 0}}">有内容</view>

<!-- 组合运算 -->
<text>{{(a + b) * c}}</text>
```

### 7.3 条件绑定

```xml
<!-- wx:if -->
<view wx:if="{{show}}">显示</view>
<view wx:if="{{count === 0}}">空</view>

<!-- wx:elif / wx:else -->
<view wx:if="{{type === 'A'}}">A</view>
<view wx:elif="{{type === 'B'}}">B</view>
<view wx:else>其他</view>

<!-- hidden vs wx:if -->
<!-- hidden: 始终渲染，只是隐藏 -->
<!-- wx:if: 条件为 false 时不渲染 -->
<view hidden="{{!show}}">hidden</view>
<view wx:if="{{show}}">wx:if</view>
```

### 7.4 列表绑定

```xml
<!-- 默认 item 和 index -->
<view wx:for="{{array}}">
  {{index}}: {{item}}
</view>

<!-- 自定义名称 -->
<view wx:for="{{array}}" wx:for-item="item" wx:for-index="index" wx:key="id">
  {{index}}: {{item.name}}
</view>

<!-- 嵌套循环 -->
<view wx:for="{{outerArray}}" wx:key="id">
  <view wx:for="{{item.innerArray}}" wx:for-item="innerItem" wx:key="id">
    {{innerItem.name}}
  </view>
</view>
```

### 7.5 扩展运算符

```xml
<!-- 对象展开 -->
<template is="userCard" data="{{...user}}"/>

<!-- 数组拼接 -->
<text>{{[1, 2, ...array]}}</text>

<!-- 模板中使用 -->
<template name="info">
  <text>{{name}}</text>
  <text>{{age}}</text>
</template>

<template is="info" data="{{...{name: '张三', age: 25}}}"/>
```

### 7.6 setData 使用规范

```javascript
// 正确用法
this.setData({
  message: 'new value',
  'user.name': '李四',        // 路径更新
  count: this.data.count + 1
});

// 错误用法 - 不要直接修改 data
// this.data.message = 'new value';  // 不会触发视图更新

// 数组操作
const list = this.data.list;
list.push({ id: 1, name: 'new' });
this.setData({ list });

// 对象更新（替换）
this.setData({
  user: {
    ...this.data.user,
    name: '王五',
    age: 30
  }
});
```

---

## 8. WXS 脚本规范

WXS（WeiXin Script）是小程序的一套脚本语言，与 JavaScript 是不同的语言，有自己的语法和特性。

### 8.1 WXS 模块定义

```xml
<!-- 定义 wxs 模块 -->
<wxs module="utils">
  // 导出函数
  module.exports = {
    formatTime: function(date) {
      var y = date.getFullYear();
      var m = date.getMonth() + 1;
      var d = date.getDate();
      return y + '-' + (m < 10 ? '0' + m : m) + '-' + (d < 10 ? '0' + d : d);
    },
    
    formatNumber: function(n) {
      return n < 10 ? '0' + n : n;
    },
    
    trim: function(str) {
      return str.replace(/\s+/g, '');
    }
  };
</wxs>
```

### 8.2 WXS 使用

```xml
<!-- 在 WXML 中使用 -->
<wxs module="utils" src="./utils.wxs"/>

<view>
  <text>{{utils.formatTime(time)}}</text>
  <text>{{utils.formatNumber(num)}}</text>
</view>

<!-- 外部文件引用 -->
<wxs module="filter" src="./filter.wxs"/>
```

### 8.3 WXS 特性说明

| 特性 | 说明 |
|------|------|
| 模块化 | 每个 wxs 是独立模块，需要 export 才能被访问 |
| 与 JS 隔离 | wxs 与 js 是两个独立的运行环境 |
| 执行顺序 | wxs 在视图层执行，比 js 先执行 |
| 兼容性 | wxs 不支持 ES6+ 语法 |
| 变量声明 | 只支持 var |
| 数据类型 | 与 JS 类似 |

### 8.4 WXS 内置函数

```javascript
// 支持的函数
console.log();           // 日志输出
parseInt();              // 转换为整数
parseFloat();            // 转换为浮点数
String();                // 转换为字符串
Number();                // 转换为数字
Boolean();               // 转换为布尔值
Array();                 // 数组构造函数
Object();                // 对象构造函数
JSON.stringify();        // JSON 序列化
JSON.parse();            // JSON 反序列化

// 不支持的特性
// - ES6+ 语法 (let, const, arrow function, class, etc.)
// - generator
// - Promise
// - async/await
```

### 8.5 完整示例

```xml
<!-- components/timeago/timeago.wxml -->
<wxs module="timeago">
module.exports = {
  format: function(timestamp) {
    var now = Date.now();
    var diff = now - timestamp;
    
    if (diff < 60000) {
      return '刚刚';
    } else if (diff < 3600000) {
      return Math.floor(diff / 60000) + '分钟前';
    } else if (diff < 86400000) {
      return Math.floor(diff / 3600000) + '小时前';
    } else if (diff < 604800000) {
      return Math.floor(diff / 86400000) + '天前';
    } else {
      var date = new Date(timestamp);
      return date.getFullYear() + '-' + 
             (date.getMonth() + 1) + '-' + 
             date.getDate();
    }
  }
};
</wxs>

<!-- 使用 -->
<view class="time">
  <text>{{timeago.format(item.createTime)}}</text>
</view>
```

---

## 附录

### A. 错误码说明

| 错误码 | 说明 |
|--------|------|
| 1001 | 页面不存在 |
| 1002 | 路径错误 |
| 1003 | AppId 错误 |
| 2000 | 文件读取失败 |
| 2001 | 文件写入失败 |
| 2002 | 文件不存在 |
| 3001 | API 调用失败 |
| 3002 | 网络请求超时 |
| 4001 | 授权失败 |
| 4002 | 登录失败 |

### B. 场景值说明

| 场景值 | 说明 |
|--------|------|
| 1001 | 发现栏小程序入口 |
| 1005 | 顶部搜索框搜索结果 |
| 1006 | 搜索框 Suggestions |
| 1010 | 收藏小程序列表 |
| 1011 | 发现栏小程序入口 |
| 1017 | 前往小程序 |
| 1019 | 微信钱包 |
| 1020 | 公众号 profile |
| 1022 | 聊天顶部置顶小程序 |
| 1023 | 安卓系统桌面 |
| 1024 | profile 右上角菜单 |
| 1025 | 扫描二维码 |
| 1026 | 长按图片识别二维码 |
| 1027 | 手机相册选取二维码 |
| 1028 | 支付完成页 |
| 1029 | 客服消息底部链接 |
| 1030 | 公众号自定义菜单 |
| 1031 | 长按图片识别小程序码 |
| 1032 | 手机相册选取小程序码 |

### C. 更新日志

| 版本 | 日期 | 说明 |
|------|------|------|
| v1.0.0 | 2024-01-01 | 初始版本 |
| v1.1.0 | 2024-06-01 | 增加组件规范 |
| v1.2.0 | 2024-12-01 | 增加 WXS 规范 |
