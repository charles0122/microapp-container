# MicroApp MCP Server

## 概述

MicroApp MCP Server 实现了 Model Context Protocol (MCP)，让 AI Agent 能够与小程序项目进行交互。

## 功能特性

### 1. 文件系统操作
- 读取小程序文件（WXML/WXSS/JS/JSON）
- 列出项目目录结构
- 获取文件内容
- 写入/更新文件

### 2. 项目分析
- 解析 app.json 配置
- 获取页面列表
- 分析组件依赖
- 获取项目元信息

### 3. 代码分析
- 理解 WXML 结构
- 分析 WXSS 样式
- 解析 JavaScript 代码
- 提取 API 调用

### 4. 开发工具
- 执行 CLI 命令
- 构建项目
- 验证代码

## 安装

```bash
cd tools/mcp-server
npm install
npm run build
```

## 使用方式

### 1. Claude Desktop 集成

在 `~/.config/claude-desktop/claude_desktop_config.json` 中添加：

```json
{
  "mcpServers": {
    "microapp": {
      "command": "node",
      "args": ["/path/to/microapp-mcp-server/dist/index.js"],
      "env": {
        "MICROAPP_PROJECT_PATH": "/path/to/your/project"
      }
    }
  }
}
```

### 2. 直接使用

```bash
# 启动 MCP Server
node dist/index.js

# 通过 stdin/stdout 通信
```

## 协议

### 请求格式

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/call",
  "params": {
    "name": "read_file",
    "arguments": {
      "path": "app.json"
    }
  }
}
```

### 响应格式

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "content": [
      {
        "type": "text",
        "text": "..."
      }
    ]
  }
}
```

## 工具列表

### filesystem

#### read_file
读取文件内容

**参数**：
- `path`: string - 文件路径（相对于项目根目录）

**返回**：文件内容

**示例**：
```json
{
  "name": "read_file",
  "arguments": { "path": "app.json" }
}
```

#### read_multiple_files
批量读取文件

**参数**：
- `paths`: string[] - 文件路径数组

#### list_directory
列出目录内容

**参数**：
- `path`: string - 目录路径
- `recursive`: boolean - 是否递归（可选）

#### get_file_info
获取文件信息

**参数**：
- `path`: string - 文件路径

### project

#### get_app_config
获取 app.json 配置

#### get_pages
获取所有页面列表

#### get_components
获取所有组件列表

#### analyze_dependencies
分析项目依赖关系

### code

#### analyze_wxml
分析 WXML 结构

**参数**：
- `path`: string - WXML 文件路径

**返回**：
- 标签列表
- 属性列表
- 事件绑定
- 数据绑定

#### analyze_js
分析 JavaScript 代码

**参数**：
- `path`: string - JS 文件路径

**返回**：
- Page() 调用
- Component() 调用
- wx.* API 调用
- 数据结构

#### find_references
查找引用

**参数**：
- `path`: string - 文件路径
- `symbol`: string - 符号名称

### tools

#### execute_command
执行 CLI 命令

**参数**：
- `command`: string - 命令名称（build/dev/create）
- `args`: string[] - 命令参数

**返回**：命令执行结果

## 示例对话

### Agent: 帮我分析这个小程序的结构

```
User: 分析这个小程序的页面结构

Assistant:
我将使用 MCP 工具来分析小程序的页面结构。

1. 首先读取 app.json 获取页面配置
2. 分析每个页面的 WXML 结构
3. 总结整体架构

让我开始：

Tool: get_app_config
Result: {
  "pages": [
    "pages/index/index",
    "pages/logs/logs"
  ],
  "window": {
    "navigationBarTitleText": "待办清单"
  }
}

Tool: read_file("pages/index/index.wxml")
Result: <view class="container">
  <view class="header">...</view>
  <view class="todo-list">...</view>
</view>

总结：
- 应用包含 2 个页面
- 首页是待办清单，有头部、列表等区域
- 使用了 Flexbox 布局
```

### Agent: 帮我创建一个新的待办事项页面

```
User: 创建一个新的待办事项详情页

Assistant:
我将帮你创建待办事项详情页。

1. 分析现有页面的结构
2. 创建新的页面文件
3. 更新 app.json 配置

Tool: read_file("pages/index/index.wxml")
Tool: read_file("app.json")

现在创建详情页：

Tool: create_file("pages/detail/index.wxml", ...)
Tool: create_file("pages/detail/index.js", ...)
Tool: create_file("pages/detail/index.json", ...)
Tool: execute_command("build")

完成！已创建详情页并更新配置。
```

## 实现细节

### 项目结构

```
mcp-server/
├── src/
│   ├── index.ts              # 入口
│   ├── server.ts             # MCP 服务器
│   ├── tools/                # 工具实现
│   │   ├── filesystem.ts
│   │   ├── project.ts
│   │   ├── code.ts
│   │   └── tools.ts
│   ├── parsers/              # 解析器
│   │   ├── wxml-parser.ts
│   │   ├── wxss-parser.ts
│   │   └── js-parser.ts
│   └── types/                # 类型定义
│       └── index.ts
├── package.json
└── tsconfig.json
```

### 核心类

```typescript
// MCP Server
class MicroAppMCPServer {
  private projectPath: string;
  
  constructor(projectPath: string) {
    this.projectPath = projectPath;
  }
  
  // 处理请求
  async handleRequest(request: MCPRequest): Promise<MCPResponse> {
    const { method, params } = request;
    
    switch (method) {
      case 'tools/call':
        return await this.handleToolCall(params);
      case 'initialize':
        return this.handleInitialize(params);
      default:
        return { error: 'Unknown method' };
    }
  }
  
  // 处理工具调用
  async handleToolCall(params: ToolCallParams): Promise<ToolResult> {
    const { name, arguments: args } = params;
    
    switch (name) {
      case 'read_file':
        return await filesystem.readFile(
          path.join(this.projectPath, args.path)
        );
      // ... 其他工具
    }
  }
}
```

## 错误处理

所有错误都会返回标准化的错误响应：

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "error": {
    "code": -32603,
    "message": "File not found",
    "data": {
      "path": "app.json"
    }
  }
}
```

## 安全考虑

1. **路径限制**：只允许访问项目目录下的文件
2. **命令白名单**：只允许执行预定义的命令
3. **沙箱执行**：命令在受限环境中执行

## 下一步

- [ ] 添加更多分析工具
- [ ] 支持代码修改（write/edit）
- [ ] 添加调试功能
- [ ] 支持多项目管理
