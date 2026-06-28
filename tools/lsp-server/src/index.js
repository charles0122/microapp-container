/**
 * MicroApp LSP Server
 * 实现 Language Server Protocol，提供完整的语言服务
 */

const {
  createConnection,
  TextDocuments,
  ProposedFeatures,
  CompletionItem,
  CompletionItemKind,
  Diagnostic,
  DiagnosticSeverity,
  Hover,
  Definition,
  Range,
  Position,
  TextDocumentSyncKind
} = require('vscode-languageserver');
const {
  TextDocument
} = require('vscode-languageserver-textdocument');
const fs = require('fs');
const path = require('path');

// ============ 创建连接 ============

const connection = createConnection(ProposedFeatures.all);

// 文档管理
const documents = new TextDocuments(TextDocument);

// 文档同步模式
documents.listen(connection);
connection.listen();

// ============ 常量定义 ============

// WXML 标签定义
const WXML_TAGS = {
  'view': { description: '视图容器', attributes: ['id', 'class', 'style', 'hidden', 'hover-class', 'bindtap', 'catchtap'] },
  'text': { description: '文本', attributes: ['selectable', 'space', 'decode', 'class', 'style'] },
  'button': { description: '按钮', attributes: ['size', 'type', 'plain', 'disabled', 'loading', 'bindtap', 'catchtap'] },
  'image': { description: '图片', attributes: ['src', 'mode', 'lazy-load', 'show-menu-by-longpress'] },
  'input': { description: '输入框', attributes: ['value', 'type', 'placeholder', 'disabled', 'maxlength', 'bindinput', 'bindblur', 'bindfocus'] },
  'textarea': { description: '多行输入框', attributes: ['value', 'placeholder', 'disabled', 'maxlength', 'auto-height'] },
  'checkbox': { description: '复选框', attributes: ['value', 'checked', 'disabled', 'bindchange'] },
  'radio': { description: '单选框', attributes: ['value', 'checked', 'disabled', 'bindchange'] },
  'switch': { description: '开关', attributes: ['checked', 'disabled', 'type', 'bindchange'] },
  'slider': { description: '滑动条', attributes: ['min', 'max', 'step', 'value', 'show-value', 'bindchange'] },
  'picker': { description: '选择器', attributes: ['mode', 'range', 'value', 'bindchange'] },
  'scroll-view': { description: '滚动视图', attributes: ['scroll-x', 'scroll-y', 'bindscroll', 'bindscrolltolower'] },
  'swiper': { description: '轮播容器', attributes: ['indicator-dots', 'autoplay', 'interval', 'circular'] },
  'swiper-item': { description: '轮播项', attributes: [] },
  'navigator': { description: '链接', attributes: ['url', 'open-type', 'hover-class'] },
  'icon': { description: '图标', attributes: ['type', 'size', 'color'] },
  'progress': { description: '进度条', attributes: ['percent', 'show-info', 'stroke-width', 'activeColor'] },
  'rich-text': { description: '富文本', attributes: ['nodes'] },
  'block': { description: '块级容器', attributes: ['wx:if', 'wx:for'] },
  'template': { description: '模板', attributes: ['name', 'is', 'data'] },
  'import': { description: '导入', attributes: ['src'] },
  'include': { description: '包含', attributes: ['src'] }
};

// WXML 通用属性
const WXML_COMMON_ATTRS = [
  'id', 'class', 'style', 'hidden',
  'bindtap', 'catchtap', 'bindlongpress', 'catchlongpress',
  'bindtouchstart', 'catchtouchstart', 'bindtouchmove', 'catchtouchmove',
  'bindtouchend', 'catchtouchend', 'bindtouchcancel', 'catchtouchcancel',
  'bindchange', 'catchchange',
  'wx:if', 'wx:elif', 'wx:else', 'wx:for', 'wx:for-item', 'wx:for-index', 'wx:key'
];

// WXSS 属性定义
const WXSS_PROPERTIES = {
  'display': { description: '显示模式', values: ['flex', 'block', 'inline-block', 'none'] },
  'flex-direction': { description: '主轴方向', values: ['row', 'column', 'row-reverse', 'column-reverse'] },
  'justify-content': { description: '主轴对齐', values: ['flex-start', 'center', 'flex-end', 'space-between', 'space-around'] },
  'align-items': { description: '交叉轴对齐', values: ['stretch', 'flex-start', 'center', 'flex-end', 'baseline'] },
  'flex-wrap': { description: '换行', values: ['nowrap', 'wrap', 'wrap-reverse'] },
  'width': { description: '宽度', values: ['auto', 'match-parent'] },
  'height': { description: '高度', values: ['auto', 'match-parent'] },
  'margin': { description: '外边距', values: [] },
  'padding': { description: '内边距', values: [] },
  'color': { description: '文字颜色', values: [] },
  'font-size': { description: '字体大小', values: [] },
  'font-weight': { description: '字体粗细', values: ['normal', 'bold', '100-900'] },
  'text-align': { description: '文本对齐', values: ['left', 'center', 'right'] },
  'background-color': { description: '背景颜色', values: [] },
  'border': { description: '边框', values: [] },
  'border-radius': { description: '圆角', values: [] },
  'position': { description: '定位', values: ['relative', 'absolute'] },
  'left': { description: '左边距', values: [] },
  'right': { description: '右边距', values: [] },
  'top': { description: '上边距', values: [] },
  'bottom': { description: '下边距', values: [] }
};

// wx.* API 定义
const WX_APIS = {
  // 存储
  'setStorage': { description: '存储数据', params: ['key', 'data'] },
  'getStorage': { description: '获取数据', params: ['key'] },
  'removeStorage': { description: '删除数据', params: ['key'] },
  'clearStorage': { description: '清空存储', params: [] },
  'getStorageInfo': { description: '获取存储信息', params: [] },
  
  // UI
  'showToast': { description: '显示提示', params: ['title', 'icon', 'duration', 'mask'] },
  'showLoading': { description: '显示加载', params: ['title', 'mask'] },
  'hideLoading': { description: '隐藏加载', params: [] },
  'hideToast': { description: '隐藏提示', params: [] },
  'showModal': { description: '显示对话框', params: ['title', 'content', 'showCancel', 'confirmText'] },
  'showActionSheet': { description: '显示操作菜单', params: ['itemList', 'itemColor'] },
  'setNavigationBarTitle': { description: '设置导航栏标题', params: ['title'] },
  'showNavigationBarLoading': { description: '显示导航栏加载', params: [] },
  'hideNavigationBarLoading': { description: '隐藏导航栏加载', params: [] },
  
  // 导航
  'navigateTo': { description: '跳转页面', params: ['url'] },
  'navigateBack': { description: '返回页面', params: ['delta'] },
  'redirectTo': { description: '重定向', params: ['url'] },
  'switchTab': { description: '切换 Tab', params: ['url'] },
  'reLaunch': { description: '重启小程序', params: ['url'] },
  'navigateBack': { description: '返回', params: ['delta'] },
  
  // 网络
  'request': { description: '发起请求', params: ['url', 'method', 'data', 'header', 'success', 'fail', 'complete'] },
  'downloadFile': { description: '下载文件', params: ['url', 'filePath'] },
  'uploadFile': { description: '上传文件', params: ['url', 'filePath', 'name'] },
  
  // 系统
  'getSystemInfo': { description: '获取系统信息', params: [] },
  'getSystemInfoSync': { description: '同步获取系统信息', params: [] },
  'getNetworkType': { description: '获取网络类型', params: [] },
  'onNetworkStatusChange': { description: '监听网络变化', params: ['success'] },
  
  // 设备
  'makePhoneCall': { description: '拨打电话', params: ['phoneNumber'] },
  'scanCode': { description: '扫码', params: ['onlyFromCamera', 'scanType'] },
  'setClipboardData': { description: '设置剪贴板', params: ['data'] },
  'getClipboardData': { description: '获取剪贴板', params: [] },
  'vibrateShort': { description: '短震动', params: [] },
  'vibrateLong': { description: '长震动', params: [] },
  
  // 交互
  'pageScrollTo': { description: '页面滚动', params: ['scrollTop', 'duration'] },
  'createSelectorQuery': { description: '创建选择器查询', params: [] },
  'createIntersectionObserver': { description: '创建交叉观察器', params: [] }
};

// ============ 功能实现 ============

// 初始化
connection.onInitialize((params) => {
  return {
    capabilities: {
      // 文本同步
      textDocumentSync: TextDocumentSyncKind.Full,
      
      // 自动补全
      completionProvider: {
        resolveProvider: true,
        triggerCharacters: ['<', ' ', '.', '"', '=']
      },
      
      // 悬浮提示
      hoverProvider: true,
      
      // 跳转到定义
      definitionProvider: true,
      
      // 诊断
      diagnosticProvider: {
        onChange: true,
        onSave: true
      }
    }
  };
});

// 文本文档打开/修改
documents.onDidOpen((event) => {
  validateDocument(event.document);
});

documents.onDidChangeContent((event) => {
  validateDocument(event.document);
});

// ============ 补全 ============

connection.onCompletion((textDocumentPosition) => {
  const document = documents.get(textDocumentPosition.textDocument.uri);
  if (!document) return [];
  
  const content = document.getText();
  const position = textDocumentPosition.position;
  const line = document.getText({
    start: { line: position.line, character: 0 },
    end: position
  });
  
  const fileName = document.uri.split('/').pop();
  const ext = path.extname(fileName);
  
  const completions = [];
  
  // WXML 文件补全
  if (ext === '.wxml') {
    // 标签补全
    if (line.endsWith('<')) {
      for (const [tag, info] of Object.entries(WXML_TAGS)) {
        completions.push({
          label: tag,
          kind: CompletionItemKind.Class,
          detail: info.description,
          documentation: info.description,
          insertText: tag
        });
      }
    }
    
    // 属性补全
    else if (line.match(/<\w+\s+\w*$/)) {
      const tagMatch = line.match(/<(\w+)/);
      if (tagMatch) {
        const tagName = tagMatch[1];
        const tagInfo = WXML_TAGS[tagName];
        
        // 标签特有属性
        if (tagInfo && tagInfo.attributes) {
          for (const attr of tagInfo.attributes) {
            completions.push({
              label: attr,
              kind: CompletionItemKind.Property,
              detail: `WXML 属性`,
              insertText: `${attr}="$1"`,
              insertTextFormat: 2 // Snippet
            });
          }
        }
        
        // 通用属性
        for (const attr of WXML_COMMON_ATTRS) {
          completions.push({
            label: attr,
            kind: CompletionItemKind.Property,
            detail: `WXML 通用属性`,
            insertText: `${attr}="$1"`,
            insertTextFormat: 2
          });
        }
      }
    }
    
    // 双花括号补全
    else if (line.includes('{{')) {
      // wx:if 等指令
      const directives = ['wx:if', 'wx:elif', 'wx:else', 'wx:for', 'wx:for-item', 'wx:for-index', 'wx:key'];
      for (const dir of directives) {
        completions.push({
          label: dir,
          kind: CompletionItemKind.Keyword,
          detail: `WXML 指令`,
          insertText: dir
        });
      }
    }
  }
  
  // JS 文件补全
  else if (ext === '.js') {
    // wx.* API 补全
    if (line.includes('wx.')) {
      for (const [api, info] of Object.entries(WX_APIS)) {
        const paramStr = info.params.length > 0 
          ? `{ ${info.params.join(', ')} }` 
          : '';
        
        completions.push({
          label: `wx.${api}`,
          kind: CompletionItemKind.Method,
          detail: info.description,
          documentation: `${info.description}\n\n参数: ${info.params.join(', ') || '无'}`,
          insertText: `${api}(${paramStr})`,
          insertTextFormat: 2
        });
      }
    }
    
    // Page/Component 补全
    else if (line.includes('Page') || line.includes('Component')) {
      completions.push({
        label: 'Page({})',
        kind: CompletionItemKind.Snippet,
        detail: '创建页面',
        insertText: [
          'Page({',
          '  data: {',
          '    $0',
          '  },',
          '',
          '  onLoad(options) {',
          '    $1',
          '  },',
          '',
          '  onReady() {',
          '    $2',
          '  }',
          '})'
        ].join('\n'),
        insertTextFormat: 2
      });
    }
  }
  
  // WXSS 文件补全
  else if (ext === '.wxss') {
    // 属性名补全
    for (const [prop, info] of Object.entries(WXSS_PROPERTIES)) {
      completions.push({
        label: prop,
        kind: CompletionItemKind.Property,
        detail: info.description,
        insertText: `${prop}: $1;`,
        insertTextFormat: 2
      });
    }
  }
  
  return completions;
});

// 补全解析
connection.onCompletionResolve((item) => {
  return item;
});

// ============ 悬浮提示 ============

connection.onHover((textDocumentPosition) => {
  const document = documents.get(textDocumentPosition.textDocument.uri);
  if (!document) return null;
  
  const content = document.getText();
  const position = textDocumentPosition.position;
  const line = document.getText({
    start: { line: position.line, character: 0 },
    end: position
  });
  
  const fileName = document.uri.split('/').pop();
  const ext = path.extname(fileName);
  
  // WXML 悬浮提示
  if (ext === '.wxml') {
    // 标签提示
    const tagMatch = line.match(/<(\w+)/);
    if (tagMatch) {
      const tagName = tagMatch[1];
      const tagInfo = WXML_TAGS[tagName];
      if (tagInfo) {
        return {
          contents: {
            kind: 'markdown',
            value: `**${tagName}**\n\n${tagInfo.description}\n\n属性:\n${tagInfo.attributes.map(a => `- \`${a}\``).join('\n')}`
          }
        };
      }
    }
    
    // 属性提示
    const attrMatch = line.match(/\s+(\w+)=["']?$/);
    if (attrMatch) {
      const attrName = attrMatch[1];
      if (WXML_COMMON_ATTRS.includes(attrName)) {
        return {
          contents: {
            kind: 'markdown',
            value: `**${attrName}**\n\nWXML 通用属性`
          }
        };
      }
    }
  }
  
  // JS 悬浮提示
  else if (ext === '.js') {
    // wx.* API 提示
    const apiMatch = line.match(/wx\.(\w+)/);
    if (apiMatch) {
      const apiName = apiMatch[1];
      const apiInfo = WX_APIS[apiName];
      if (apiInfo) {
        return {
          contents: {
            kind: 'markdown',
            value: `**wx.${apiName}()**\n\n${apiInfo.description}\n\n参数:\n${apiInfo.params.map(p => `- \`${p}\``).join('\n')}`
          }
        };
      }
    }
  }
  
  // WXSS 悬浮提示
  else if (ext === '.wxss') {
    // 属性提示
    const propMatch = line.match(/(\w+)\s*:/);
    if (propMatch) {
      const propName = propMatch[1];
      const propInfo = WXSS_PROPERTIES[propName];
      if (propInfo) {
        let valueStr = '';
        if (propInfo.values.length > 0) {
          valueStr = `\n\n可选值:\n${propInfo.values.map(v => `- \`${v}\``).join('\n')}`;
        }
        
        return {
          contents: {
            kind: 'markdown',
            value: `**${propName}**\n\n${propInfo.description}${valueStr}`
          }
        };
      }
    }
  }
  
  return null;
});

// ============ 诊断 ============

function validateDocument(document) {
  const content = document.getText();
  const fileName = document.uri.split('/').pop();
  const ext = path.extname(fileName);
  
  const diagnostics = [];
  
  if (ext === '.wxml') {
    validateWxml(content, diagnostics);
  }
  
  else if (ext === '.wxss') {
    validateWxss(content, diagnostics);
  }
  
  else if (ext === '.js') {
    validateJs(content, diagnostics);
  }
  
  else if (ext === '.json') {
    validateJson(content, diagnostics, fileName);
  }
  
  connection.sendDiagnostics({
    uri: document.uri,
    diagnostics: diagnostics
  });
}

function validateWxml(content, diagnostics) {
  const lines = content.split('\n');
  
  lines.forEach((line, index) => {
    // 检查未闭合的标签
    const openTags = line.match(/<(\w+)[^/>]*$/g);
    if (openTags) {
      diagnostics.push({
        severity: DiagnosticSeverity.Warning,
        range: {
          start: { line: index, character: 0 },
          end: { line: index, character: line.length }
        },
        message: '标签未闭合',
        source: 'MicroApp LSP'
      });
    }
    
    // 检查双花括号语法
    const doubleBraces = line.match(/\{\{[^}]*$/g);
    if (doubleBraces) {
      // 检查是否有多余的 {{
      const matches = line.match(/\{\{/g);
      const closeMatches = line.match(/\}\}/g);
      if (matches && (!closeMatches || matches.length > closeMatches.length)) {
        diagnostics.push({
          severity: DiagnosticSeverity.Warning,
          range: {
            start: { line: index, character: 0 },
            end: { line: index, character: line.length }
          },
          message: '双花括号未闭合',
          source: 'MicroApp LSP'
        });
      }
    }
  });
}

function validateWxss(content, diagnostics) {
  const lines = content.split('\n');
  
  lines.forEach((line, index) => {
    // 检查未闭合的大括号
    const openBraces = (line.match(/\{/g) || []).length;
    const closeBraces = (line.match(/\}/g) || []).length;
    
    // 简单检查：行末有未闭合的大括号
    if (line.trim().endsWith('{') || line.match(/[^:]\s*$/)) {
      // 可能的问题
    }
  });
}

function validateJs(content, diagnostics) {
  const lines = content.split('\n');
  
  lines.forEach((line, index) => {
    // 检查 Page/Component 调用
    if (line.includes('Page(') && !line.includes(');')) {
      diagnostics.push({
        severity: DiagnosticSeverity.Warning,
        range: {
          start: { line: index, character: 0 },
          end: { line: index, character: line.length }
        },
        message: 'Page() 调用可能未正确闭合',
        source: 'MicroApp LSP'
      });
    }
  });
}

function validateJson(content, diagnostics, fileName) {
  try {
    JSON.parse(content);
  } catch (err) {
    diagnostics.push({
      severity: DiagnosticSeverity.Error,
      range: {
        start: { line: 0, character: 0 },
        end: { line: 0, character: 0 }
      },
      message: `JSON 解析错误: ${err.message}`,
      source: 'MicroApp LSP'
    });
  }
}

// ============ 启动 ============

console.error('MicroApp LSP Server 已启动');
