# MicroApp LSP Server

## 概述

MicroApp LSP Server 实现了 Language Server Protocol (LSP)，提供完整的语言服务功能。

## 功能特性

### 1. 自动补全
- **WXML 标签补全**：25+ 内置标签
- **WXML 属性补全**：标签属性 + 通用属性
- **WXSS 属性补全**：100+ CSS 属性
- **wx.* API 补全**：60+ API，含参数和示例

### 2. 悬浮提示
- WXML 标签文档
- WXML 属性说明
- WXSS 属性说明
- wx.* API 文档

### 3. 实时诊断
- WXML 语法检查
- WXSS 语法检查
- JavaScript 语法检查
- JSON 格式验证

### 4. 跳转到定义
- 组件引用跳转
- API 定义跳转

## 安装

```bash
cd tools/lsp-server
npm install
npm run build
```

## 使用方式

### 1. VSCode 配置

创建 `.vscode/extensions.json`：

```json
{
  "recommendations": ["microapp.microapp-lsp"]
}
```

创建 `.vscode/settings.json`：

```json
{
  "microapp-lsp.serverPath": "./node_modules/@microapp/lsp-server/dist/index.js",
  "microapp-lsp.enabled": true
}
```

### 2. Neovim 配置

使用 `nvim-lspconfig`：

```lua
local lspconfig = require('lspconfig')

lspconfig.microapp.setup({
  cmd = { "node", "/path/to/lsp-server/dist/index.js" },
  filetypes = { "wxml", "wxss" },
  rootPatterns = { "app.json" },
  settings = {}
})
```

### 3. 其他编辑器

LSP Server 支持标准输入输出（stdio）通信，可以与任何支持 LSP 的编辑器集成。

```bash
# 启动 LSP Server
node dist/index.js

# 通过 stdio 通信
```

## 协议

LSP Server 使用标准 JSON-RPC 2.0 协议：

### 初始化请求

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "initialize",
  "params": {
    "processId": 1234,
    "rootUri": "file:///path/to/project",
    "capabilities": {}
  }
}
```

### 响应

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "capabilities": {
      "textDocumentSync": 1,
      "completionProvider": { "resolveProvider": true },
      "hoverProvider": true,
      "definitionProvider": true
    }
  }
}
```

## 服务能力

### 文本同步
- Full 同步模式
- 文档打开/修改/保存监听

### 自动补全

**触发字符**：
- `<` - 触发 WXML 标签补全
- ` ` (空格) - 触发属性补全
- `.` - 触发 wx.* API 补全
- `"` - 触发属性值补全
- `=` - 触发属性值补全

**补全类型**：
| 类型 | 说明 |
|------|------|
| Class | WXML 标签 |
| Property | 属性 |
| Method | wx.* API |
| Snippet | 代码片段 |
| Keyword | 关键字 |

### 悬浮提示

显示鼠标悬停时的文档信息：

**WXML**：
- 标签说明
- 属性说明

**WXSS**：
- CSS 属性说明
- 可选值

**JavaScript**：
- wx.* API 文档
- 参数列表

### 诊断

实时检查代码问题：

| 严重级别 | 说明 |
|----------|------|
| Error | 语法错误（如 JSON 格式错误） |
| Warning | 警告（如标签未闭合） |
| Information | 提示信息 |
| Hint | 编码提示 |

## 支持的文件类型

| 文件类型 | 扩展名 | 服务 |
|----------|--------|------|
| WXML | `.wxml` | 标签、属性、指令补全 |
| WXSS | `.wxss` | CSS 属性补全 |
| JavaScript | `.js` | wx.* API 补全 |
| JSON | `.json` | 格式验证 |

## 配置选项

### serverPath
LSP Server 路径

```json
{
  "microapp-lsp.serverPath": "./node_modules/@microapp/lsp-server/dist/index.js"
}
```

### enabled
启用/禁用

```json
{
  "microapp-lsp.enabled": true
}
```

## 示例

### 1. 输入 `<` 时

显示 WXML 标签补全列表：

```
view    - 视图容器
text    - 文本
button  - 按钮
image   - 图片
input   - 输入框
...
```

### 2. 输入属性时

```
<view class="container" |
```

显示属性补全：

```
bindtap      - 点击事件
catchtap     - 点击事件（阻止冒泡）
wx:if        - 条件渲染
wx:for       - 列表渲染
hidden       - 是否隐藏
class        - 样式类名
style        - 内联样式
```

### 3. 输入 wx. 时

```
wx.
```

显示 API 补全：

```
wx.setStorage  - 存储数据
wx.getStorage  - 获取数据
wx.showToast   - 显示提示
wx.navigateTo  - 跳转页面
wx.request     - 发起请求
...
```

### 4. 悬浮提示

```
Page({
  onLoad() {
    wx.
  }
})
```

鼠标悬停在 `wx.` 上时显示：

```
wx.request(url, method, data, header)

发起网络请求

参数:
- url: string
- method: GET | POST
- data: any
- header: object
```

## 实现细节

### 项目结构

```
lsp-server/
├── src/
│   ├── index.js              # 入口
│   └── ...
├── package.json
└── tsconfig.json
```

### 核心功能

1. **连接管理**：使用 `vscode-languageserver` 创建连接
2. **文档管理**：使用 `TextDocuments` 管理打开的文档
3. **补全**：根据文件类型和上下文返回补全项
4. **悬浮提示**：提供鼠标悬停时的文档信息
5. **诊断**：实时检查代码问题

## 与 VSCode 插件的关系

VSCode 插件使用 VSCode Extension API，而 LSP Server 提供标准协议接口。

**VSCode 插件**：
- 直接使用 VSCode API
- 功能更丰富（侧边栏、命令等）
- 只能用于 VSCode

**LSP Server**：
- 使用标准 LSP 协议
- 可用于任何编辑器
- 专注于语言服务

**推荐方案**：
1. VSCode 用户使用 VSCode 插件
2. 其他编辑器用户使用 LSP Server
3. AI Agent 使用 MCP Server

## 下一步

- [ ] 添加跳转到定义功能
- [ ] 添加查找引用功能
- [ ] 添加代码格式化
- [ ] 添加重构功能
- [ ] 支持更多编辑器
