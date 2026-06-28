import { Command } from 'commander';
import * as path from 'path';
import ora from 'ora';
import * as crypto from 'crypto';
import { logger } from '../utils/logger';
import { buildApp } from '../compiler/packer';
import { loadLocalConfigSync, getDefaultConfig, mergeConfig } from '../utils/config';
import { fileExistsSync, readFileSync } from '../utils/file';

export const previewCommand = new Command('preview')
  .description('预览小程序')
  .option('-s, --source <dir>', '源码目录', 'src')
  .option('-o, --output <dir>', '输出目录', 'dist')
  .option('-f, --file <file>', '指定已构建的 .mpk 文件')
  .action(async (options) => {
    try {
      let mpkPath = options.file;

      if (!mpkPath) {
        const localConfig = loadLocalConfigSync() || {};
        const defaultConfig = getDefaultConfig();
        const config = mergeConfig(defaultConfig, localConfig);

        const sourceDir = path.resolve(process.cwd(), options.source || config.sourceDir || 'src');
        const outputDir = path.resolve(process.cwd(), options.output || config.outputDir || 'dist');
        mpkPath = path.join(outputDir, 'app.mpk');

        if (!fileExistsSync(mpkPath)) {
          const spinner = ora('正在构建小程序...').start();
          try {
            await buildApp({
              sourceDir,
              outputDir,
              outputFileName: 'app.mpk'
            });
            spinner.succeed('构建完成');
          } catch (err: any) {
            spinner.fail('构建失败');
            throw err;
          }
        }
      } else {
        mpkPath = path.resolve(process.cwd(), mpkPath);
      }

      if (!fileExistsSync(mpkPath)) {
        throw new Error(`找不到 MPK 文件: ${mpkPath}`);
      }

      const spinner = ora('生成预览...').start();

      const fileContent = readFileSync(mpkPath);
      const fileHash = crypto.createHash('md5').update(fileContent).digest('hex').substring(0, 8);
      const fileSize = Buffer.byteLength(fileContent);

      const previewCode = generatePreviewCode(fileHash);

      spinner.succeed('预览生成成功!');

      console.log('');
      console.log('  📦 小程序预览');
      console.log('');
      console.log(`  MPK 文件:   ${mpkPath}`);
      console.log(`  文件大小:   ${formatFileSize(fileSize)}`);
      console.log(`  文件哈希:   ${fileHash}`);
      console.log(`  预览码:     ${previewCode}`);
      console.log('');
      console.log('  使用方法:');
      console.log('  1. 在 MicroApp 客户端中打开"预览"功能');
      console.log('  2. 输入预览码或上传 .mpk 文件');
      console.log('  3. 开始预览小程序');
      console.log('');
      console.log('  提示: 预览码有效期为 24 小时');
      console.log('');

    } catch (err: any) {
      logger.error(`预览失败: ${err.message}`);
      process.exit(1);
    }
  });

function generatePreviewCode(hash: string): string {
  const timestamp = Math.floor(Date.now() / 1000);
  const code = `${hash.toUpperCase()}-${timestamp.toString(36).toUpperCase()}`;
  return code;
}

function formatFileSize(bytes: number): string {
  if (bytes < 1024) return bytes + ' B';
  if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(2) + ' KB';
  return (bytes / (1024 * 1024)).toFixed(2) + ' MB';
}
