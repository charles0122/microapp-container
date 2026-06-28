# Agent 集成指南

本文档介绍如何将 MicroApp MCP/LSP Server 与 AI Agent 集成，实现智能小程序开发。

## 🎯 集成架构

```
┌─────────────────────────────────────────────────────┐
│                    AI Agent                          │
│                                                      │
│  Claude / GPT-4 / 其他 Agent                        │
└─────────────────────────────────────────────────────┘
                    ↓
        ┌─────────────────────────┐
        │    MCP Protocol         │
        │  (Model Context Protocol)│
        └─────────────────────────┘
                    ↓
        ┌─────────────────────────┐
        │   MicroApp MCP Server   │
        │                         │
        │  • 读取文件              │
        │  • 分析项目              │
        │  • 执行命令              │
        │  • 搜索代码              │
        └─────────────────────────┘
                    ↓
        ┌─────────────────────────┐
        │     小程序项目           │
        │                         │
        │  • WXML 页面            │
        │  • WXSS 样式            │
        │  • JavaScript          │
        │  • app.json            │
        └─────────────────────────┘
```

## 🚀 Claude Desktop 集成

### 1. 安装 MCP Server

```bash
cd /workspace/tools/mcp-server
npm install
npm run build
```

### 2. 配置 Claude Desktop

编辑 `~/.config/claude-desktop/claude_desktop_config.json`：

```json
{
  "mcpServers": {
    "microapp": {
      "command": "node",
      "args": ["/absolute/path/to/workspace/tools/mcp-server/dist/index.js"],
      "env": {
        "MICROAPP_PROJECT_PATH": "/absolute/path/to/your/microapp-project"
      }
    }
  }
}
```

### 3. 重启 Claude Desktop

关闭并重新打开 Claude Desktop，MCP Server 将自动启动。

## 📝 Agent 使用示例

### 示例 1：分析项目结构

```
User: 请分析这个小程序的结构，包括页面数量、使用的技术和主要功能。

Assistant: 
我来分析这个小程序的结构。

Tool: get_app_config
Tool: get_pages
Tool: analyze_project

[分析结果]
- 应用名称：待办清单
- 页面数量：2 个
- 技术栈：WXML + WXSS + JavaScript
- 主要功能：
  1. 待办事项列表
  2. 添加/删除待办
  3. 完成状态管理
  4. 数据持久化
```

### 示例 2：创建新页面

```
User: 帮我创建一个新的设置页面，包含用户偏好设置和清除缓存功能。

Assistant: 
我来为你创建设置页面。

首先，让我了解一下现有的页面结构：

Tool: get_pages
Tool: read_file
  arguments: {"path": "pages/index/index.wxml"}

现在创建设置页面：

Tool: create_file
  arguments: {
    "path": "pages/settings/settings.js",
    "content": "..."
  }

Tool: create_file
  arguments: {
    "path": "pages/settings/settings.wxml",
    "content": "..."
  }

更新 app.json：

Tool: read_file
  arguments: {"path": "app.json"}
  
Tool: update_file
  arguments: {
    "path": "app.json",
    "patches": [...]
  }

✅ 设置页面已创建，包含：
- 用户偏好设置区域
- 清除缓存功能
- 关于信息展示
```

### 示例 3：添加新功能

```
User: 在待办列表页面添加优先级功能，每个待办事项可以设置高、中、低三种优先级。

Assistant: 
我来为待办事项添加优先级功能。

首先分析现有代码：

Tool: read_file
  arguments: {"path": "pages/index/index.js"}
Tool: read_file
  arguments: {"path": "pages/index/index.wxml"}

现在更新代码：

1. 修改 JavaScript 添加优先级字段
2. 修改 WXML 添加优先级选择器
3. 修改样式添加优先级颜色

Tool: update_file
  arguments: {
    "path": "pages/index/index.js",
    "patches": [
      {
        "type": "add",
        "path": "data.todos",
        "value": {priority: "medium"}
      }
    ]
  }

✅ 优先级功能已添加！
```

### 示例 4：修复问题

```
User: 用户反映待办事项添加后没有保存，重启小程序后数据丢失。帮我检查一下代码。

Assistant: 
我来检查数据持久化的实现。

Tool: analyze_js
  arguments: {"path": "pages/index/index.js"}

代码分析：
- 使用 wx.setStorage 保存数据
- 使用 wx.getStorage 加载数据

让我测试一下保存功能：

Tool: execute_command
  arguments: {"command": "build"}

构建成功，现在让我检查代码：

Tool: search_code
  arguments: {"query": "setStorage", "fileType": "js"}

发现问题：onAdd 方法中调用了 setStorage，但 onLoad 中没有调用 getStorage。

修复方案：
1. 在 onLoad 中添加 loadTodos 方法
2. 初始化时加载已保存的数据

Tool: update_file
  arguments: {
    "path": "pages/index/index.js",
    "patches": [...]
  }

✅ 问题已修复！
```

## 🔧 MCP 工具详解

### 文件系统工具

#### read_file
读取文件内容

```typescript
Tool: read_file
arguments: {
  path: "app.json"  // 相对于项目根目录
}
```

#### list_directory
列出目录内容

```typescript
Tool: list_directory
arguments: {
  path: "pages",           // 目录路径
  recursive: true          // 是否递归
}
```

#### get_file_info
获取文件信息

```typescript
Tool: get_file_info
arguments: {
  path: "app.json"
}
```

### 项目分析工具

#### get_app_config
获取 app.json 配置

```typescript
Tool: get_app_config
```

#### get_pages
获取所有页面列表

```typescript
Tool: get_pages
```

#### get_components
获取所有组件

```typescript
Tool: get_components
```

#### analyze_project
分析整个项目

```typescript
Tool: analyze_project
```

### 代码分析工具

#### analyze_wxml
分析 WXML 文件

```typescript
Tool: analyze_wxml
arguments: {
  path: "pages/index/index.wxml"
}
```

#### analyze_js
分析 JavaScript 文件

```typescript
Tool: analyze_js
arguments: {
  path: "pages/index/index.js"
}
```

### 搜索工具

#### search_code
搜索代码内容

```typescript
Tool: search_code
arguments: {
  query: "wx.setStorage",  // 搜索关键词
  fileType: "js"           // 文件类型过滤
}
```

### 开发工具

#### execute_command
执行 CLI 命令

```typescript
Tool: execute_command
arguments: {
  command: "build",         // 命令名称
  args: ["--production"]   // 命令参数
}
```

## 💻 自定义 Agent 集成

### Python 示例

```python
import json
import subprocess
import socket

class MicroAppAgent:
    def __init__(self, project_path):
        self.project_path = project_path
        self.server_process = None
        self.socket = None
    
    def start_mcp_server(self):
        """启动 MCP Server"""
        # 启动服务器进程
        self.server_process = subprocess.Popen(
            ['node', 'dist/index.js'],
            env={'MICROAPP_PROJECT_PATH': self.project_path},
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE
        )
        
        # 连接 socket
        self.socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        self.socket.connect(('127.0.0.1', 3333))
    
    def call_tool(self, tool_name, arguments):
        """调用 MCP 工具"""
        request = {
            'jsonrpc': '2.0',
            'id': 1,
            'method': 'tools/call',
            'params': {
                'name': tool_name,
                'arguments': arguments
            }
        }
        
        # 发送请求
        self.socket.sendall(json.dumps(request).encode() + b'\n')
        
        # 接收响应
        response = self.socket.recv(4096)
        return json.loads(response)
    
    def analyze_project(self):
        """分析项目"""
        return self.call_tool('analyze_project', {})
    
    def read_file(self, path):
        """读取文件"""
        return self.call_tool('read_file', {'path': path})
    
    def search_code(self, query, file_type='all'):
        """搜索代码"""
        return self.call_tool('search_code', {
            'query': query,
            'fileType': file_type
        })
```

### Node.js 示例

```javascript
const net = require('net');
const { spawn } = require('child_process');

class MicroAppAgent {
  constructor(projectPath) {
    this.projectPath = projectPath;
    this.socket = null;
    this.requestId = 0;
  }

  async start() {
    // 启动 MCP Server
    this.process = spawn('node', ['dist/index.js'], {
      env: { MICROAPP_PROJECT_PATH: this.projectPath },
      stdio: ['pipe', 'pipe', 'pipe']
    });

    // 连接 socket
    await new Promise((resolve) => {
      this.process.stdout.on('data', (data) => {
        if (data.toString().includes('已启动')) {
          resolve();
        }
      });
    });

    this.socket = net.createConnection(3333, '127.0.0.1');
    
    await new Promise(resolve => {
      this.socket.on('connect', resolve);
    });
  }

  async callTool(toolName, args = {}) {
    const id = ++this.requestId;
    
    const request = {
      jsonrpc: '2.0',
      id,
      method: 'tools/call',
      params: { name: toolName, arguments: args }
    };

    return new Promise((resolve, reject) => {
      this.socket.write(JSON.stringify(request) + '\n');
      
      this.socket.once('data', (data) => {
        const response = JSON.parse(data.toString());
        resolve(response.result);
      });
    });
  }

  async analyzeProject() {
    return this.callTool('analyze_project');
  }

  async readFile(path) {
    return this.callTool('read_file', { path });
  }

  async searchCode(query, fileType = 'all') {
    return this.callTool('search_code', { query, fileType });
  }
}

// 使用示例
async function main() {
  const agent = new MicroAppAgent('/path/to/project');
  
  await agent.start();
  
  const result = await agent.analyzeProject();
  console.log('项目分析:', result);
  
  const appConfig = await agent.readFile('app.json');
  console.log('App 配置:', appConfig);
}

main();
```

## 🎨 高级用法

### 1. 多项目支持

```javascript
// 动态切换项目
class MultiProjectAgent {
  constructor() {
    this.currentProject = null;
  }

  async switchProject(projectPath) {
    // 关闭当前连接
    if (this.socket) {
      this.socket.destroy();
    }
    
    // 重启服务器
    this.currentProject = projectPath;
    await this.start();
  }

  async createNewProject(name, template) {
    // 创建新项目
    await this.callTool('execute_command', {
      command: 'create',
      args: [name, '--template', template]
    });
    
    // 切换到新项目
    await this.switchProject(`/${name}`);
  }
}
```

### 2. 批量操作

```javascript
// 批量读取文件
async function batchRead(agent, paths) {
  const promises = paths.map(path => agent.readFile(path));
  return Promise.all(promises);
}

// 批量分析页面
async function analyzeAllPages(agent) {
  const { pages } = await agent.callTool('get_pages', {});
  
  const analyses = await Promise.all(
    pages.map(page => agent.callTool('analyze_wxml', {
      path: `${page}.wxml`
    }))
  );
  
  return pages.map((page, i) => ({
    page,
    analysis: analyses[i]
  }));
}
```

### 3. 智能搜索

```javascript
// 智能搜索 API 使用
async function findApiUsage(agent, apiName) {
  const results = await agent.searchCode(apiName, 'js');
  
  return results.map(r => ({
    file: r.file,
    line: r.line,
    context: r.content
  }));
}

// 查找所有数据绑定
async function findDataBindings(agent, dataKey) {
  const results = await agent.searchCode(`{{${dataKey}}}`, 'wxml');
  
  return results.map(r => ({
    file: r.file,
    line: r.line,
    usage: r.content
  }));
}
```

## 📊 错误处理

### 工具调用失败

```javascript
try {
  const result = await agent.readFile('nonexistent.json');
} catch (error) {
  // 处理错误
  console.error('读取文件失败:', error);
}
```

### 网络错误

```javascript
this.socket.on('error', (err) => {
  console.error('连接错误:', err.message);
  
  // 自动重连
  setTimeout(() => {
    this.reconnect();
  }, 1000);
});
```

## 🔒 安全考虑

### 1. 路径限制
- 所有文件操作限制在项目目录内
- 不允许访问系统敏感文件
- 防止路径遍历攻击

### 2. 命令白名单
- 只允许执行预定义的命令
- build, dev, preview 等
- 禁止危险的系统命令

### 3. 沙箱执行
- 命令在受限环境中执行
- 超时限制（60秒）
- 输出限制

## 🚀 性能优化

### 1. 缓存
- 缓存项目结构
- 缓存文件内容
- 避免重复读取

### 2. 批量操作
- 合并多个读取请求
- 并行执行分析

### 3. 增量更新
- 只更新变化的文件
- 使用文件监视器

## 📝 最佳实践

### 1. 错误处理
```javascript
// 总是使用 try-catch
try {
  await agent.callTool('tool_name', args);
} catch (err) {
  console.error('操作失败:', err.message);
}
```

### 2. 资源清理
```javascript
// 关闭连接
async function cleanup() {
  if (this.socket) {
    this.socket.destroy();
  }
  if (this.process) {
    this.process.kill();
  }
}
```

### 3. 日志记录
```javascript
// 记录操作
function logOperation(tool, args, result) {
  console.log(`[${new Date().toISOString()}] ${tool}`, {
    args,
    resultSize: JSON.stringify(result).length
  });
}
```

## 🎯 下一步

- [ ] 支持更多 Agent 平台
- [ ] 添加更多工具
- [ ] 优化性能
- [ ] 增强安全性
