import { Command } from 'commander';
import * as path from 'path';
import * as http from 'http';
import * as fs from 'fs';
import { logger } from '../utils/logger';
import { buildApp, watchAndBuild } from '../compiler/packer';
import { loadLocalConfigSync, getDefaultConfig, mergeConfig } from '../utils/config';
import { fileExistsSync, readFileSync } from '../utils/file';

const MIME_TYPES: Record<string, string> = {
  '.html': 'text/html',
  '.js': 'application/javascript',
  '.json': 'application/json',
  '.css': 'text/css',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.gif': 'image/gif',
  '.svg': 'image/svg+xml',
  '.mpk': 'application/zip',
};

function getMimeType(filePath: string): string {
  const ext = path.extname(filePath).toLowerCase();
  return MIME_TYPES[ext] || 'application/octet-stream';
}

export const devCommand = new Command('dev')
  .description('启动开发服务器')
  .option('-s, --source <dir>', '源码目录', 'src')
  .option('-o, --output <dir>', '输出目录', 'dist')
  .option('-p, --port <port>', '服务器端口', '3000')
  .option('-h, --host <host>', '服务器主机', 'localhost')
  .option('--no-open', '不自动打开浏览器')
  .action(async (options) => {
    try {
      const localConfig = loadLocalConfigSync() || {};
      const defaultConfig = getDefaultConfig();
      const config = mergeConfig(defaultConfig, localConfig);

      const sourceDir = path.resolve(process.cwd(), options.source || config.sourceDir || 'src');
      const outputDir = path.resolve(process.cwd(), options.output || config.outputDir || 'dist');
      const port = parseInt(options.port || config.devServer?.port || 3000, 10);
      const host = options.host || config.devServer?.host || 'localhost';

      logger.info('正在启动开发服务器...');

      const buildOptions = {
        sourceDir,
        outputDir,
        watch: true
      };

      await watchAndBuild(buildOptions);

      const server = http.createServer((req, res) => {
        let urlPath = req.url || '/';
        if (urlPath === '/') {
          urlPath = '/index.html';
        }

        let filePath = path.join(outputDir, urlPath);

        if (!fileExistsSync(filePath)) {
          if (urlPath === '/index.html') {
            const html = generateDevPage(outputDir);
            res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
            res.end(html);
            return;
          }
          res.writeHead(404, { 'Content-Type': 'text/plain' });
          res.end('Not Found');
          return;
        }

        const mimeType = getMimeType(filePath);
        const content = readFileSync(filePath);
        res.writeHead(200, { 'Content-Type': mimeType });
        res.end(content);
      });

      server.listen(port, host, () => {
        logger.success(`开发服务器已启动: http://${host}:${port}`);
        logger.info(`源码目录: ${sourceDir}`);
        logger.info(`输出目录: ${outputDir}`);
        console.log('');
        console.log('  预览页面:');
        console.log(`    http://${host}:${port}`);
        console.log('');
        console.log('  按 Ctrl+C 停止服务器');
        console.log('');
      });

      process.on('SIGINT', () => {
        logger.info('正在停止开发服务器...');
        server.close();
        process.exit(0);
      });

    } catch (err: any) {
      logger.error(`启动开发服务器失败: ${err.message}`);
      process.exit(1);
    }
  });

function generateDevPage(outputDir: string): string {
  const appJsonPath = path.join(outputDir, 'app.json');
  let appInfo = '';

  if (fileExistsSync(appJsonPath)) {
    try {
      const content = readFileSync(appJsonPath);
      const data = JSON.parse(content);
      appInfo = JSON.stringify(data, null, 2);
    } catch (e) {
      appInfo = '无法读取 app.json';
    }
  }

  return `
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>MicroApp Dev Server</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      background: #f5f5f5;
      color: #333;
      padding: 40px 20px;
    }
    .container {
      max-width: 800px;
      margin: 0 auto;
      background: #fff;
      border-radius: 12px;
      padding: 32px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.1);
    }
    h1 {
      color: #1890ff;
      margin-bottom: 24px;
      font-size: 28px;
    }
    .status {
      display: inline-block;
      background: #f6ffed;
      color: #52c41a;
      padding: 4px 12px;
      border-radius: 4px;
      font-size: 14px;
      margin-bottom: 24px;
    }
    .section {
      margin-bottom: 24px;
    }
    .section h2 {
      font-size: 18px;
      margin-bottom: 12px;
      color: #333;
    }
    pre {
      background: #f6f8fa;
      padding: 16px;
      border-radius: 8px;
      overflow-x: auto;
      font-size: 13px;
      line-height: 1.5;
    }
    .info-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
      gap: 12px;
    }
    .info-card {
      background: #f9f9f9;
      padding: 16px;
      border-radius: 8px;
    }
    .info-card .label {
      font-size: 12px;
      color: #999;
      margin-bottom: 4px;
    }
    .info-card .value {
      font-size: 14px;
      font-weight: 500;
      color: #333;
      word-break: break-all;
    }
    .mpk-link {
      display: inline-block;
      margin-top: 12px;
      padding: 8px 16px;
      background: #1890ff;
      color: #fff;
      text-decoration: none;
      border-radius: 6px;
      font-size: 14px;
    }
    .mpk-link:hover {
      background: #40a9ff;
    }
  </style>
</head>
<body>
  <div class="container">
    <h1>MicroApp 开发服务器</h1>
    <span class="status">● 运行中</span>

    <div class="section">
      <h2>构建产物</h2>
      <div class="info-grid">
        <div class="info-card">
          <div class="label">输出目录</div>
          <div class="value">${outputDir}</div>
        </div>
        <div class="info-card">
          <div class="label">MPK 文件</div>
          <div class="value">app.mpk</div>
        </div>
      </div>
      <a href="/app.mpk" class="mpk-link" download>下载 app.mpk</a>
    </div>

    <div class="section">
      <h2>App 配置</h2>
      <pre>${appInfo || '等待构建完成...'}</pre>
    </div>

    <div class="section">
      <h2>使用说明</h2>
      <ul style="padding-left: 20px; line-height: 2;">
        <li>修改源码文件会自动重新构建</li>
        <li>构建产物保存在 dist 目录</li>
        <li>下载 .mpk 文件可导入 MicroApp 运行时预览</li>
      </ul>
    </div>
  </div>
</body>
</html>
  `.trim();
}
