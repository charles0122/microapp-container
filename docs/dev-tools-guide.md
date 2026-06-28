# MicroApp 开发者工具文档

## 📅 日期：2026年6月28日
## 🎯 目标：提供完整的小程序开发工具链

---

## 📦 工具总览

MicroApp 提供完整的开发者工具链，帮助开发者高效地创建、开发、调试和发布小程序。

| 工具 | 说明 | 位置 |
|------|------|------|
| **CLI 工具** | 命令行工具，创建/构建/打包/运行小程序 | [tools/cli](../tools/cli/README.md) |
| **VSCode 插件** | 代码编辑器扩展，语法高亮/智能提示/调试 | [tools/vscode-extension](../tools/vscode-extension/README.md) |
| **小程序模板** | 官方提供的项目模板 | [examples/todo-app](../examples/todo-app) |

---

## 🚀 快速开始

### 1. 安装 CLI 工具

```bash
# 从源码构建
cd tools/cli
npm install
npm run build

# 全局链接（可选）
npm link

# 验证安装
mp --version
# 或
microapp --version
```

### 2. 安装 VSCode 插件

```bash
# 从源码构建
cd tools/vscode-extension
npm install
npm run compile

# 在 VSCode 中按 F5 启动开发宿主进行测试
# 或使用 vsce 打包
npm install -g @vscode/vsce
vsce package
```

### 3. 创建第一个小程序

```bash
# 使用 CLI 创建项目
mp create my-todo-app

# 选择模板
# → 默认模板
# → Todo 待办清单

# 进入项目
cd my-todo-app

# 构建项目
mp build

# 开发模式
mp dev
```

---

## 💻 CLI 工具详解

### 命令列表

| 命令 | 说明 | 示例 |
|------|------|------|
| `create` | 创建新的小程序项目 | `mp create my-app --template todo` |
| `build` | 构建小程序 | `mp build --production` |
| `dev` | 开发模式（热重载） | `mp dev --port 3000` |
| `preview` | 预览小程序 | `mp preview` |
| `config` | 配置管理 | `mp config list` |
| `help` | 查看帮助 | `mp help create` |

### create 命令

**功能**：创建新的小程序项目

```bash
# 交互式创建
mp create <project-name>

# 指定模板
mp create my-app --template default
mp create my-app --template todo

# 跳过交互
mp create my-app --template default --force
```

**支持的模板**：
- `default` - 默认模板，包含简单的 Hello World
- `todo` - Todo 待办清单，完整示例
- `blank` - 空白项目（可在 CLI 中扩展）

**创建后的项目结构**：
```
my-app/
├── app.js
├── app.json
├── app.wxss
├── pages/
│   └── index/
│       ├── index.js
│       ├── index.wxml
│       ├── index.wxss
│       └── index.json
└── README.md
```

### build 命令

**功能**：编译构建小程序

```bash
# 构建
mp build

# 生产环境构建（压缩优化）
mp build --production

# 监听模式（文件变化自动重新构建）
mp build --watch

# 指定输出目录
mp build --output dist/
```

**构建输出**：
```
dist/
├── app.json
├── app.js
├── app.wxss
├── manifest.json           # 小程序清单
└── pages/
    └── index/
        ├── index.js
        ├── index.wxml.json  # 编译后的 WXML AST
        ├── index.wxss.json  # 编译后的 WXSS 规则
        └── index.json
```

**构建产物**：
- `.wxml.json` - WXML 编译后的 AST JSON
- `.wxss.json` - WXSS 编译后的样式规则
- `.mpk` - 打包后的小程序包（zip 格式）

### dev 命令

**功能**：启动开发服务器，支持热重载

```bash
# 启动开发服务器
mp dev

# 指定端口
mp dev --port 3000

# 指定 host
mp dev --host 0.0.0.0
```

**开发服务器功能**：
- 自动编译 WXML/WXSS/JS
- 文件变化自动重新构建
- 提供静态文件服务
- WebSocket 通知前端刷新

### preview 命令

**功能**：预览小程序

```bash
# 预览当前项目
mp preview

# 预览指定路径
mp preview ./dist
```

### config 命令

**功能**：管理全局和项目配置

```bash
# 查看所有配置
mp config list

# 查看单个配置
mp config get <key>

# 设置配置
mp config set <key> <value>

# 删除配置
mp config delete <key>
```

**配置项**：
| 配置项 | 说明 | 默认值 |
|--------|------|--------|
| `server.host` | 开发服务器地址 | `localhost` |
| `server.port` | 开发服务器端口 | `3000` |
| `build.output` | 输出目录 | `dist` |
| `build.watch` | 监听模式 | `false` |

---

## 🔌 VSCode 插件详解

### 功能特性

#### 1. 语法高亮
- ✅ WXML 语法高亮
  - 标签名、属性名、属性值
  - 插值表达式 `{{}}`
  - 指令 `wx:if`, `wx:for`
  - 事件绑定 `bindtap`, `catchtap`

- ✅ WXSS 语法高亮
  - 选择器、属性名、属性值
  - 颜色、单位
  - 注释

#### 2. 智能提示

**WXML 标签补全**
- 25+ 内置标签：view, text, button, image, input 等
- 触发方式：输入 `<` 或 Ctrl+Space

**WXML 属性补全**
- 每个标签的特有属性
- 通用属性：id, class, style, hidden
- 事件属性：bindtap, catchtap, bindinput 等
- 指令属性：wx:if, wx:for, wx:key 等
- 触发方式：标签内输入空格

**WXSS 属性补全**
- 100+ CSS 属性
- 属性值智能提示
- 触发方式：输入 `:` 或自动

**wx.* API 补全**
- 60+ wx 内置 API
- 包含参数说明和示例代码
- 触发方式：输入 `wx.`

#### 3. 悬浮提示
- WXML 标签悬浮显示详细文档
- WXML 属性悬浮显示说明
- 支持 Markdown 格式文档

#### 4. 代码片段

**WXML 代码片段**（25+）
| 前缀 | 说明 |
|------|------|
| `view` | View 容器 |
| `text` | Text 文本 |
| `button` | Button 按钮 |
| `input` | Input 输入框 |
| `image` | Image 图片 |
| `for` | wx:for 列表渲染 |
| `if` | wx:if 条件渲染 |
| `bindtap` | 点击事件绑定 |
| `page` | 完整页面模板 |

**JavaScript 代码片段**（50+）
| 前缀 | 说明 |
|------|------|
| `page` | Page() 页面模板 |
| `app` | App() 应用模板 |
| `component` | Component() 组件模板 |
| `setData` | setData 调用 |
| `wx.setStorage` | wx.setStorage 调用 |
| `wx.getStorage` | wx.getStorage 调用 |
| `wx.showToast` | wx.showToast 调用 |
| `wx.showModal` | wx.showModal 调用 |
| `wx.navigateTo` | wx.navigateTo 调用 |
| `wx.request` | wx.request 网络请求 |

**WXSS 代码片段**（30+）
| 前缀 | 说明 |
|------|------|
| `flex` | Flexbox 布局 |
| `flex-c` | Flex 居中 |
| `flex-col` | Flex 垂直布局 |
| `pos-a` | 绝对定位 |
| `pos-r` | 相对定位 |
| `text-c` | 文本居中 |

#### 5. 侧边栏

**小程序树视图**
- 显示小程序页面列表
- 显示组件列表
- 点击文件快速跳转
- 自动刷新

### 使用方式

#### 安装插件
1. 打开 VSCode
2. 按 `F5` 启动扩展开发宿主
3. 或安装 `.vsix` 文件

#### 打开小程序项目
1. File → Open Folder
2. 选择小程序项目根目录
3. 插件会自动激活

#### 使用智能提示
- 打开 `.wxml` 文件，输入 `<` 查看标签补全
- 打开 `.wxss` 文件，输入属性名查看补全
- 打开 `.js` 文件，输入 `wx.` 查看 API 补全

#### 使用侧边栏
1. 点击左侧活动栏的 MicroApp 图标
2. 查看小程序页面树
3. 点击页面文件快速打开

---

## 📝 开发工作流

### 完整开发流程

```
1. 创建项目
   ↓
2. 编写代码
   ├── WXML 页面结构
   ├── WXSS 页面样式
   └── JS 页面逻辑
   ↓
3. 实时预览（mp dev）
   ↓
4. 调试修复
   ↓
5. 构建打包（mp build）
   ↓
6. 上传发布
```

### 快速开发技巧

#### 1. 使用代码片段
在 VSCode 中输入 `page` 然后按 Tab，快速生成完整的页面模板：

```javascript
Page({
  data: {
    // 页面数据
  },

  onLoad(options) {
    // 页面加载
  },

  onReady() {
    // 页面渲染完成
  },

  onShow() {
    // 页面显示
  },

  onHide() {
    // 页面隐藏
  },

  onUnload() {
    // 页面卸载
  }
});
```

#### 2. 使用 CLI 快速创建

```bash
# 创建新页面
# （可扩展 CLI 添加此功能）
```

#### 3. 热重载开发

```bash
# 启动开发服务器
mp dev

# 修改文件后自动重新编译
```

---

## 🎨 项目模板

### 默认模板 (default)

最简单的 Hello World 模板，包含最基本的页面结构。

```
pages/index/
├── index.js      # 简单的 Page() 结构
├── index.wxml    # 包含 Hello World 文本
├── index.wxss    # 基础样式
└── index.json    # 页面配置
```

### Todo 模板 (todo)

完整的 Todo 待办清单示例，包含所有常用功能。

**功能**：
- ✅ 添加待办事项
- ✅ 标记完成/未完成
- ✅ 删除待办
- ✅ 筛选显示
- ✅ 统计进度
- ✅ 数据持久化

**技术要点**：
- `wx:for` 列表渲染
- `wx:if` 条件渲染
- `bindtap` 事件绑定
- `setData` 数据更新
- `wx.setStorage` 本地存储
- 完整的 WXSS Flexbox 布局

---

## 🔧 高级用法

### 自定义模板

你可以创建自己的项目模板：

1. 创建模板目录
2. 放入模板文件
3. 在 CLI 中注册模板

```bash
# 使用自定义模板
mp create my-app --template /path/to/template
```

### 配置文件

在项目根目录创建 `microapp.config.js`：

```javascript
module.exports = {
  // 项目配置
  project: {
    name: 'my-app',
    version: '1.0.0',
  },
  
  // 构建配置
  build: {
    output: 'dist',
    production: false,
    sourcemap: true,
  },
  
  // 开发服务器配置
  devServer: {
    port: 3000,
    host: 'localhost',
    hotReload: true,
  },
  
  // 插件配置
  plugins: [],
};
```

---

## 📚 API 参考

### wx.Storage API

```javascript
// 存储数据
wx.setStorage({
  key: 'todos',
  data: todos,
  success() { console.log('保存成功'); },
  fail(err) { console.error('保存失败', err); }
});

// 获取数据
wx.getStorage({
  key: 'todos',
  success(res) { console.log(res.data); },
  fail() { console.log('未找到'); }
});

// 删除数据
wx.removeStorage({ key: 'todos' });

// 清空存储
wx.clearStorage();
```

### wx.UI API

```javascript
// 显示提示
wx.showToast({
  title: '成功',
  icon: 'success',
  duration: 2000
});

// 显示加载
wx.showLoading({ title: '加载中...' });
wx.hideLoading();

// 显示对话框
wx.showModal({
  title: '提示',
  content: '确定要删除吗？',
  success(res) {
    if (res.confirm) {
      console.log('用户点击确定');
    }
  }
});
```

### wx.Navigation API

```javascript
// 跳转页面
wx.navigateTo({ url: '/pages/detail/index?id=1' });

// 返回页面
wx.navigateBack({ delta: 1 });

// 重定向
wx.redirectTo({ url: '/pages/login/index' });
```

### wx.Network API

```javascript
// 网络请求
wx.request({
  url: 'https://api.example.com/todos',
  method: 'GET',
  success(res) {
    console.log(res.data);
  },
  fail(err) {
    console.error(err);
  }
});
```

### wx.System API

```javascript
// 获取系统信息
wx.getSystemInfo({
  success(res) {
    console.log(res.platform);    // ios/android
    console.log(res.screenWidth); // 屏幕宽度
    console.log(res.screenHeight);
  }
});
```

---

## 🎯 最佳实践

### 1. 项目结构规范

```
your-app/
├── app.js              # 应用入口
├── app.json           # 应用配置
├── app.wxss          # 全局样式
├── pages/             # 页面目录
│   ├── index/
│   │   ├── index.js
│   │   ├── index.wxml
│   │   ├── index.wxss
│   │   └── index.json
│   └── detail/
│       └── ...
├── components/        # 组件目录
│   └── todo-item/
│       ├── index.js
│       ├── index.wxml
│       ├── index.wxss
│       └── index.json
├── utils/            # 工具函数
│   └── util.js
└── images/           # 图片资源
```

### 2. 命名规范

- 文件：小写加连字符（`user-info.wxml`）
- 变量：小驼峰（`userName`）
- 常量：大写下划线（`MAX_COUNT`）
- 类名：BEM 或语义化

### 3. 性能优化

- 合理使用 `setData`，避免频繁调用
- 列表渲染务必指定 `wx:key`
- 图片使用合适的尺寸和格式
- 大文件分包加载

### 4. 调试技巧

- 使用 `console.log` 输出调试信息
- 使用 VSCode 断点调试
- 利用开发服务器热重载

---

## ❓ 常见问题

### CLI 相关

**Q: 如何更新 CLI？**
A: 在 CLI 目录执行 `git pull && npm install && npm run build`

**Q: 构建失败怎么办？**
A: 检查文件语法是否正确，查看错误提示，或使用 `--debug` 模式查看详细日志

### VSCode 插件相关

**Q: 智能提示不工作？**
A: 确保文件后缀是 `.wxml` / `.wxss`，尝试重启 VSCode

**Q: 语法高亮不正确？**
A: 可能是 tmLanguage 文件的问题，可以提 Issue 反馈

---

## 📞 反馈与支持

- GitHub Issues: 提交 bug 和功能建议
- 文档: 查看详细文档
- 社区: 加入开发者社区

---

## 🚀 下一步

- [ ] 调试器功能
- [ ] 性能分析工具
- [ ] 插件系统
- [ ] 更多项目模板
- [ ] 云开发支持

---

**开始你的小程序开发之旅吧！** 🎉
