#!/usr/bin/env node

/**
 * MicroApp MCP Server
 * 实现 Model Context Protocol，让 AI Agent 能够与小程序项目交互
 */

const net = require('net');
const fs = require('fs');
const path = require('path');
const { spawn } = require('child_process');

// ============ 配置 ============
const PROJECT_PATH = process.env.MICROAPP_PROJECT_PATH || process.cwd();
const PORT = process.env.MICROAPP_MCP_PORT || 3333;

// ============ 日志 ============
const logger = {
  info: (msg) => console.error(`[INFO] ${new Date().toISOString()} ${msg}`),
  error: (msg) => console.error(`[ERROR] ${new Date().toISOString()} ${msg}`),
  debug: (msg) => {
    if (process.env.DEBUG) {
      console.error(`[DEBUG] ${new Date().toISOString()} ${msg}`);
    }
  }
};

// ============ 工具实现 ============

const tools = {
  // 文件系统工具
  filesystem: {
    name: 'read_file',
    description: '读取小程序文件内容（WXML/WXSS/JS/JSON）',
    inputSchema: {
      type: 'object',
      properties: {
        path: {
          type: 'string',
          description: '文件路径（相对于项目根目录）'
        }
      },
      required: ['path']
    },
    handler: async (args) => {
      const fullPath = path.join(PROJECT_PATH, args.path);
      validatePath(fullPath);
      
      const content = fs.readFileSync(fullPath, 'utf-8');
      return {
        success: true,
        content: content,
        path: args.path
      };
    }
  },

  list_directory: {
    name: 'list_directory',
    description: '列出目录内容',
    inputSchema: {
      type: 'object',
      properties: {
        path: {
          type: 'string',
          description: '目录路径（相对于项目根目录）'
        },
        recursive: {
          type: 'boolean',
          description: '是否递归列出子目录',
          default: false
        }
      },
      required: ['path']
    },
    handler: async (args) => {
      const fullPath = path.join(PROJECT_PATH, args.path);
      validatePath(fullPath);
      
      const items = fs.readdirSync(fullPath, { withFileTypes: true });
      const result = items.map(item => ({
        name: item.name,
        type: item.isDirectory() ? 'directory' : 'file',
        path: path.join(args.path, item.name)
      }));
      
      return {
        success: true,
        items: result,
        path: args.path
      };
    }
  },

  get_file_info: {
    name: 'get_file_info',
    description: '获取文件信息',
    inputSchema: {
      type: 'object',
      properties: {
        path: {
          type: 'string',
          description: '文件路径'
        }
      },
      required: ['path']
    },
    handler: async (args) => {
      const fullPath = path.join(PROJECT_PATH, args.path);
      validatePath(fullPath);
      
      const stats = fs.statSync(fullPath);
      return {
        success: true,
        info: {
          path: args.path,
          size: stats.size,
          created: stats.birthtime,
          modified: stats.mtime,
          isDirectory: stats.isDirectory(),
          isFile: stats.isFile()
        }
      };
    }
  },

  // 项目分析工具
  get_app_config: {
    name: 'get_app_config',
    description: '获取 app.json 配置',
    inputSchema: {
      type: 'object',
      properties: {}
    },
    handler: async () => {
      const appJsonPath = path.join(PROJECT_PATH, 'app.json');
      validatePath(appJsonPath);
      
      const config = JSON.parse(fs.readFileSync(appJsonPath, 'utf-8'));
      return {
        success: true,
        config: config
      };
    }
  },

  get_pages: {
    name: 'get_pages',
    description: '获取所有页面列表',
    inputSchema: {
      type: 'object',
      properties: {}
    },
    handler: async () => {
      const appJsonPath = path.join(PROJECT_PATH, 'app.json');
      validatePath(appJsonPath);
      
      const config = JSON.parse(fs.readFileSync(appJsonPath, 'utf-8'));
      const pages = config.pages || [];
      
      // 读取每个页面的信息
      const pagesInfo = pages.map(pagePath => {
        const pageDir = path.join(PROJECT_PATH, pagePath);
        const pageName = path.basename(pagePath);
        const files = {};
        
        ['js', 'wxml', 'wxss', 'json'].forEach(ext => {
          const filePath = path.join(pageDir, `${pageName}.${ext}`);
          if (fs.existsSync(filePath)) {
            files[ext] = {
              path: `${pagePath}.${ext}`,
              size: fs.statSync(filePath).size
            };
          }
        });
        
        return {
          path: pagePath,
          name: pageName,
          files: files
        };
      });
      
      return {
        success: true,
        pages: pages,
        pagesInfo: pagesInfo,
        total: pages.length
      };
    }
  },

  get_components: {
    name: 'get_components',
    description: '获取所有组件列表',
    inputSchema: {
      type: 'object',
      properties: {}
    },
    handler: async () => {
      const componentsDir = path.join(PROJECT_PATH, 'components');
      let components = [];
      
      if (fs.existsSync(componentsDir)) {
        const items = fs.readdirSync(componentsDir, { withFileTypes: true });
        components = items
          .filter(item => item.isDirectory())
          .map(item => item.name);
      }
      
      return {
        success: true,
        components: components,
        total: components.length
      };
    }
  },

  // 代码分析工具
  analyze_wxml: {
    name: 'analyze_wxml',
    description: '分析 WXML 文件结构',
    inputSchema: {
      type: 'object',
      properties: {
        path: {
          type: 'string',
          description: 'WXML 文件路径'
        }
      },
      required: ['path']
    },
    handler: async (args) => {
      const fullPath = path.join(PROJECT_PATH, args.path);
      validatePath(fullPath);
      
      const content = fs.readFileSync(fullPath, 'utf-8');
      const analysis = analyzeWxml(content);
      
      return {
        success: true,
        analysis: analysis,
        path: args.path
      };
    }
  },

  analyze_js: {
    name: 'analyze_js',
    description: '分析 JavaScript 文件',
    inputSchema: {
      type: 'object',
      properties: {
        path: {
          type: 'string',
          description: 'JS 文件路径'
        }
      },
      required: ['path']
    },
    handler: async (args) => {
      const fullPath = path.join(PROJECT_PATH, args.path);
      validatePath(fullPath);
      
      const content = fs.readFileSync(fullPath, 'utf-8');
      const analysis = analyzeJs(content);
      
      return {
        success: true,
        analysis: analysis,
        path: args.path
      };
    }
  },

  analyze_project: {
    name: 'analyze_project',
    description: '分析整个项目结构',
    inputSchema: {
      type: 'object',
      properties: {}
    },
    handler: async () => {
      // 读取 app.json
      const appJsonPath = path.join(PROJECT_PATH, 'app.json');
      let appConfig = null;
      
      if (fs.existsSync(appJsonPath)) {
        appConfig = JSON.parse(fs.readFileSync(appJsonPath, 'utf-8'));
      }
      
      // 统计文件
      const stats = countFiles(PROJECT_PATH);
      
      // 分析所有页面
      const pagesAnalysis = [];
      if (appConfig && appConfig.pages) {
        for (const pagePath of appConfig.pages) {
          const pageDir = path.join(PROJECT_PATH, pagePath);
          const pageName = path.basename(pagePath);
          
          // 读取 WXML
          const wxmlPath = path.join(pageDir, `${pageName}.wxml`);
          let wxmlContent = '';
          if (fs.existsSync(wxmlPath)) {
            wxmlContent = fs.readFileSync(wxmlPath, 'utf-8');
          }
          
          // 读取 JS
          const jsPath = path.join(pageDir, `${pageName}.js`);
          let jsContent = '';
          if (fs.existsSync(jsPath)) {
            jsContent = fs.readFileSync(jsPath, 'utf-8');
          }
          
          pagesAnalysis.push({
            path: pagePath,
            name: pageName,
            wxmlLines: wxmlContent.split('\n').length,
            jsLines: jsContent.split('\n').length,
            tags: analyzeWxml(wxmlContent).tags,
            wxApis: analyzeJs(jsContent).wxApis
          });
        }
      }
      
      return {
        success: true,
        projectName: appConfig?.window?.navigationBarTitleText || 'Unknown',
        config: appConfig,
        files: stats,
        pages: pagesAnalysis,
        totalPages: pagesAnalysis.length
      };
    }
  },

  // 开发工具
  execute_command: {
    name: 'execute_command',
    description: '执行 CLI 命令',
    inputSchema: {
      type: 'object',
      properties: {
        command: {
          type: 'string',
          description: '命令名称（build/dev/create/preview）'
        },
        args: {
          type: 'array',
          items: { type: 'string' },
          description: '命令参数',
          default: []
        }
      },
      required: ['command']
    },
    handler: async (args) => {
      const { command, args: cmdArgs = [] } = args;
      
      // 检查是否是允许的命令
      const allowedCommands = ['build', 'preview', 'dev'];
      if (!allowedCommands.includes(command)) {
        return {
          success: false,
          error: `命令 "${command}" 不允许执行。只允许: ${allowedCommands.join(', ')}`
        };
      }
      
      // 查找 CLI 工具
      const cliPath = path.join(__dirname, '../cli/dist/index.js');
      if (!fs.existsSync(cliPath)) {
        return {
          success: false,
          error: 'CLI 工具未构建。请先运行 npm run build'
        };
      }
      
      // 执行命令
      return new Promise((resolve) => {
        const proc = spawn('node', [cliPath, command, ...cmdArgs], {
          cwd: PROJECT_PATH,
          stdio: 'pipe'
        });
        
        let stdout = '';
        let stderr = '';
        
        proc.stdout.on('data', (data) => {
          stdout += data.toString();
        });
        
        proc.stderr.on('data', (data) => {
          stderr += data.toString();
        });
        
        proc.on('close', (code) => {
          resolve({
            success: code === 0,
            command: `microapp ${command}`,
            exitCode: code,
            stdout: stdout,
            stderr: stderr
          });
        });
        
        // 超时 60 秒
        setTimeout(() => {
          proc.kill();
          resolve({
            success: false,
            error: '命令执行超时（60秒）'
          });
        }, 60000);
      });
    }
  },

  search_code: {
    name: 'search_code',
    description: '搜索代码中的内容',
    inputSchema: {
      type: 'object',
      properties: {
        query: {
          type: 'string',
          description: '搜索关键词'
        },
        fileType: {
          type: 'string',
          description: '文件类型（wxml/js/wxss）',
          enum: ['wxml', 'js', 'wxss', 'json', 'all']
        }
      },
      required: ['query']
    },
    handler: async (args) => {
      const { query, fileType = 'all' } = args;
      const results = [];
      
      const extensions = fileType === 'all' 
        ? ['.wxml', '.js', '.wxss', '.json']
        : [`.${fileType}`];
      
      function searchDir(dir) {
        if (!fs.existsSync(dir)) return;
        
        const items = fs.readdirSync(dir, { withFileTypes: true });
        
        for (const item of items) {
          const fullPath = path.join(dir, item.name);
          
          // 跳过 node_modules 等目录
          if (['node_modules', '.git', 'dist', 'build'].includes(item.name)) {
            continue;
          }
          
          if (item.isDirectory()) {
            searchDir(fullPath);
          } else if (item.isFile()) {
            const ext = path.extname(item.name);
            if (extensions.includes(ext)) {
              const content = fs.readFileSync(fullPath, 'utf-8');
              const lines = content.split('\n');
              
              lines.forEach((line, index) => {
                if (line.toLowerCase().includes(query.toLowerCase())) {
                  results.push({
                    file: fullPath.replace(PROJECT_PATH, ''),
                    line: index + 1,
                    content: line.trim()
                  });
                }
              });
            }
          }
        }
      }
      
      searchDir(PROJECT_PATH);
      
      return {
        success: true,
        query: query,
        results: results,
        total: results.length
      };
    }
  }
};

// ============ 辅助函数 ============

function validatePath(fullPath) {
  // 确保路径在项目目录下
  if (!fullPath.startsWith(PROJECT_PATH)) {
    throw new Error(`路径 "${fullPath}" 不在项目目录内`);
  }
  
  if (!fs.existsSync(fullPath)) {
    throw new Error(`文件不存在: ${fullPath}`);
  }
}

function analyzeWxml(content) {
  const tags = [];
  const bindings = [];
  const events = [];
  
  // 提取标签
  const tagRegex = /<(\w+)/g;
  let match;
  while ((match = tagRegex.exec(content)) !== null) {
    const tagName = match[1];
    if (!['template', 'import', 'include', 'wxs'].includes(tagName)) {
      tags.push(tagName);
    }
  }
  
  // 提取数据绑定
  const bindingRegex = /\{\{([^}]+)\}\}/g;
  while ((match = bindingRegex.exec(content)) !== null) {
    bindings.push(match[1].trim());
  }
  
  // 提取事件绑定
  const eventRegex = /bind(\w+)=|catch(\w+)=/g;
  while ((match = eventRegex.exec(content)) !== null) {
    events.push(match[1] || match[2]);
  }
  
  // 统计标签数量
  const tagCounts = {};
  tags.forEach(tag => {
    tagCounts[tag] = (tagCounts[tag] || 0) + 1;
  });
  
  return {
    tags: [...new Set(tags)],
    tagCounts: tagCounts,
    bindings: [...new Set(bindings)],
    events: [...new Set(events)],
    totalLines: content.split('\n').length
  };
}

function analyzeJs(content) {
  const wxApis = [];
  const pages = [];
  const components = [];
  
  // 提取 wx.* API 调用
  const apiRegex = /wx\.(\w+)/g;
  let match;
  while ((match = apiRegex.exec(content)) !== null) {
    wxApis.push(match[1]);
  }
  
  // 提取 Page() 调用
  const pageRegex = /Page\s*\(/g;
  while ((match = pageRegex.exec(content)) !== null) {
    pages.push('Page');
  }
  
  // 提取 Component() 调用
  const componentRegex = /Component\s*\(/g;
  while ((match = componentRegex.exec(content)) !== null) {
    components.push('Component');
  }
  
  // 提取 data 对象
  const dataRegex = /data\s*:\s*\{([^}]+)\}/g;
  const dataFields = [];
  while ((match = dataRegex.exec(content)) !== null) {
    const fields = match[1].split(',').map(s => s.trim());
    dataFields.push(...fields.filter(f => f));
  }
  
  return {
    wxApis: [...new Set(wxApis)],
    pages: pages.length,
    components: components.length,
    dataFields: [...new Set(dataFields)],
    totalLines: content.split('\n').length
  };
}

function countFiles(dir, stats = { wxml: 0, js: 0, wxss: 0, json: 0 }) {
  if (!fs.existsSync(dir)) return stats;
  
  const items = fs.readdirSync(dir, { withFileTypes: true });
  
  for (const item of items) {
    if (['node_modules', '.git', 'dist', 'build'].includes(item.name)) {
      continue;
    }
    
    const fullPath = path.join(dir, item.name);
    
    if (item.isDirectory()) {
      countFiles(fullPath, stats);
    } else if (item.isFile()) {
      const ext = path.extname(item.name);
      if (ext === '.wxml') stats.wxml++;
      if (ext === '.js') stats.js++;
      if (ext === '.wxss') stats.wxss++;
      if (ext === '.json') stats.json++;
    }
  }
  
  return stats;
}

// ============ MCP 协议处理 ============

let requestId = 0;

function createResponse(id, result) {
  return JSON.stringify({
    jsonrpc: '2.0',
    id: id,
    result: result
  });
}

function createError(id, code, message, data = null) {
  const error = { code, message };
  if (data) error.data = data;
  return JSON.stringify({
    jsonrpc: '2.0',
    id: id,
    error: error
  });
}

async function handleRequest(request) {
  const { id, method, params } = request;
  
  logger.debug(`处理请求: ${method}`);
  
  try {
    // 初始化
    if (method === 'initialize') {
      return createResponse(id, {
        protocolVersion: '2024-11-05',
        capabilities: {
          tools: {}
        },
        serverInfo: {
          name: 'microapp-mcp-server',
          version: '1.0.0'
        }
      });
    }
    
    // 获取工具列表
    if (method === 'tools/list') {
      const toolList = Object.values(tools).map(tool => ({
        name: tool.name,
        description: tool.description,
        inputSchema: tool.inputSchema
      }));
      
      return createResponse(id, { tools: toolList });
    }
    
    // 调用工具
    if (method === 'tools/call') {
      const { name, arguments: args = {} } = params;
      
      const tool = Object.values(tools).find(t => t.name === name);
      if (!tool) {
        return createError(id, -32602, `未知工具: ${name}`);
      }
      
      try {
        const result = await tool.handler(args);
        return createResponse(id, {
          content: [
            {
              type: 'text',
              text: JSON.stringify(result, null, 2)
            }
          ]
        });
      } catch (err) {
        return createError(id, -32603, err.message);
      }
    }
    
    // 窗口通知
    if (method === 'notifications/initialized') {
      return ''; // 无响应
    }
    
    return createError(id, -32601, `不支持的方法: ${method}`);
    
  } catch (err) {
    logger.error(`处理请求失败: ${err.message}`);
    return createError(id, -32603, err.message);
  }
}

// ============ 主程序 ============

logger.info(`MicroApp MCP Server 启动中...`);
logger.info(`项目路径: ${PROJECT_PATH}`);
logger.info(`端口: ${PORT}`);

// 创建 TCP 服务器
const server = net.createServer((socket) => {
  logger.info('新的 Agent 连接');
  
  let buffer = '';
  
  socket.on('data', async (data) => {
    buffer += data.toString();
    
    // 尝试解析完整的 JSON
    try {
      const request = JSON.parse(buffer);
      buffer = '';
      
      const response = await handleRequest(request);
      if (response) {
        socket.write(response + '\n');
      }
    } catch (err) {
      if (err.message !== 'Unexpected end of JSON input') {
        logger.error(`解析请求失败: ${err.message}`);
      }
    }
  });
  
  socket.on('error', (err) => {
    logger.error(`连接错误: ${err.message}`);
  });
  
  socket.on('close', () => {
    logger.info('连接关闭');
  });
});

server.listen(PORT, '127.0.0.1', () => {
  logger.info(`✅ MicroApp MCP Server 已启动`);
  logger.info(`监听: 127.0.0.1:${PORT}`);
  logger.info(`项目: ${PROJECT_PATH}`);
});

// 优雅关闭
process.on('SIGINT', () => {
  logger.info('正在关闭...');
  server.close();
  process.exit(0);
});

process.on('SIGTERM', () => {
  logger.info('正在关闭...');
  server.close();
  process.exit(0);
});
