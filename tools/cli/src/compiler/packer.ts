import * as fs from 'fs-extra';
import * as path from 'path';
import archiver from 'archiver';
import { Readable } from 'stream';
import { CompiledApp, CompiledPage } from '../types';
import { parseWxml } from './wxml';
import { parseWxss } from './wxss';
import {
  readFile,
  readJsonFile,
  writeJsonFile,
  ensureDir,
  glob,
  fileExists,
} from '../utils/file';
import { logger } from '../utils/logger';

export interface BuildOptions {
  sourceDir: string;
  outputDir: string;
  outputFileName?: string;
  watch?: boolean;
}

export async function buildApp(options: BuildOptions): Promise<CompiledApp> {
  const { sourceDir, outputDir } = options;

  logger.info('开始构建小程序...');

  const appConfig = await readJsonFile(path.join(sourceDir, 'app.json'));
  const appJsPath = path.join(sourceDir, 'app.js');
  const appWxssPath = path.join(sourceDir, 'app.wxss');

  let appJs = '';
  if (await fileExists(appJsPath)) {
    appJs = await readFile(appJsPath);
  }

  let appWxss: any[] = [];
  if (await fileExists(appWxssPath)) {
    const appWxssContent = await readFile(appWxssPath);
    appWxss = parseWxss(appWxssContent);
  }

  const pages: CompiledPage[] = [];

  for (const pagePath of appConfig.pages) {
    const compiledPage = await compilePage(sourceDir, pagePath);
    pages.push(compiledPage);
    logger.success(`编译页面: ${pagePath}`);
  }

  const compiledApp: CompiledApp = {
    config: appConfig,
    appJs,
    appWxss,
    pages,
  };

  await ensureDir(outputDir);
  await writeJsonFile(path.join(outputDir, 'app.json'), compiledApp);

  const outputFileName = options.outputFileName || 'app.mpk';
  const outputPath = path.join(outputDir, outputFileName);
  await createMpkPackage(outputDir, outputPath, compiledApp);

  logger.success(`构建完成! 输出文件: ${outputPath}`);

  return compiledApp;
}

async function compilePage(sourceDir: string, pagePath: string): Promise<CompiledPage> {
  const pageDir = path.join(sourceDir, pagePath);
  const pageName = path.basename(pagePath);

  const wxmlPath = path.join(pageDir, `${pageName}.wxml`);
  const wxssPath = path.join(pageDir, `${pageName}.wxss`);
  const jsPath = path.join(pageDir, `${pageName}.js`);
  const jsonPath = path.join(pageDir, `${pageName}.json`);

  let wxmlContent = '';
  if (await fileExists(wxmlPath)) {
    wxmlContent = await readFile(wxmlPath);
  }

  let wxssContent = '';
  if (await fileExists(wxssPath)) {
    wxssContent = await readFile(wxssPath);
  }

  let jsContent = '';
  if (await fileExists(jsPath)) {
    jsContent = await readFile(jsPath);
  }

  let jsonContent: any = {};
  if (await fileExists(jsonPath)) {
    jsonContent = await readJsonFile(jsonPath);
  }

  return {
    path: pagePath,
    wxml: parseWxml(wxmlContent),
    wxss: parseWxss(wxssContent),
    js: jsContent,
    json: jsonContent,
  };
}

async function createMpkPackage(
  outputDir: string,
  outputPath: string,
  compiledApp: CompiledApp
): Promise<void> {
  return new Promise((resolve, reject) => {
    const output = fs.createWriteStream(outputPath);
    const archive = archiver('zip', {
      zlib: { level: 9 },
    });

    output.on('close', () => {
      logger.info(`打包完成: ${archive.pointer()} bytes`);
      resolve();
    });

    archive.on('error', (err) => {
      reject(err);
    });

    archive.pipe(output);

    const appJson = JSON.stringify(compiledApp.config, null, 2);
    archive.append(appJson, { name: 'app.json' });

    archive.append(compiledApp.appJs, { name: 'app.js' });

    const appWxssJson = JSON.stringify(compiledApp.appWxss, null, 2);
    archive.append(appWxssJson, { name: 'app.wxss.json' });

    for (const page of compiledApp.pages) {
      const pageDir = `pages/${page.path.split('/').pop()}`;

      const wxmlJson = JSON.stringify(page.wxml, null, 2);
      archive.append(wxmlJson, { name: `${pageDir}/wxml.json` });

      const wxssJson = JSON.stringify(page.wxss, null, 2);
      archive.append(wxssJson, { name: `${pageDir}/wxss.json` });

      archive.append(page.js, { name: `${pageDir}/index.js` });

      const pageJson = JSON.stringify(page.json, null, 2);
      archive.append(pageJson, { name: `${pageDir}/index.json` });
    }

    archive.finalize();
  });
}

export async function watchAndBuild(options: BuildOptions): Promise<void> {
  const { sourceDir, outputDir } = options;

  logger.info('启动监听模式...');

  const chokidar = require('chokidar');
  const watcher = chokidar.watch(sourceDir, {
    ignored: /(^|[\/\\])\../,
    persistent: true,
  });

  let isBuilding = false;
  let buildTimeout: NodeJS.Timeout | null = null;

  const scheduleBuild = () => {
    if (buildTimeout) clearTimeout(buildTimeout);
    buildTimeout = setTimeout(async () => {
      if (isBuilding) return;
      isBuilding = true;
      try {
        await buildApp(options);
      } catch (err: any) {
        logger.error(`构建失败: ${err.message}`);
      } finally {
        isBuilding = false;
      }
    }, 300);
  };

  watcher.on('change', (filePath: string) => {
    logger.info(`文件变化: ${filePath}`);
    scheduleBuild();
  });

  watcher.on('add', (filePath: string) => {
    logger.info(`新增文件: ${filePath}`);
    scheduleBuild();
  });

  watcher.on('unlink', (filePath: string) => {
    logger.info(`删除文件: ${filePath}`);
    scheduleBuild();
  });

  watcher.on('ready', () => {
    logger.success('监听已启动，等待文件变化...');
    scheduleBuild();
  });
}
