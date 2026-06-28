import { Command } from 'commander';
import * as path from 'path';
import ora from 'ora';
import { logger } from '../utils/logger';
import { buildApp, watchAndBuild } from '../compiler/packer';
import { loadLocalConfigSync, getDefaultConfig, mergeConfig } from '../utils/config';

export const buildCommand = new Command('build')
  .description('构建小程序')
  .option('-s, --source <dir>', '源码目录', 'src')
  .option('-o, --output <dir>', '输出目录', 'dist')
  .option('-w, --watch', '监听模式（热重载）')
  .option('-f, --filename <name>', '输出文件名', 'app.mpk')
  .action(async (options) => {
    try {
      const localConfig = loadLocalConfigSync() || {};
      const defaultConfig = getDefaultConfig();
      const config = mergeConfig(defaultConfig, localConfig);

      const sourceDir = path.resolve(process.cwd(), options.source || config.sourceDir || 'src');
      const outputDir = path.resolve(process.cwd(), options.output || config.outputDir || 'dist');

      const buildOptions = {
        sourceDir,
        outputDir,
        outputFileName: options.filename,
        watch: options.watch || false
      };

      if (options.watch) {
        logger.info('监听模式，文件变化将自动重新构建');
        await watchAndBuild(buildOptions);
      } else {
        const spinner = ora('正在构建...').start();

        try {
          await buildApp(buildOptions);
          spinner.succeed('构建完成!');
        } catch (err: any) {
          spinner.fail('构建失败');
          throw err;
        }
      }

    } catch (err: any) {
      logger.error(`构建失败: ${err.message}`);
      process.exit(1);
    }
  });
