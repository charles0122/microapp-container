import { Command } from 'commander';
import { logger } from '../utils/logger';
import {
  loadGlobalConfig,
  loadLocalConfig,
  saveGlobalConfig,
  saveLocalConfig,
  getConfigValue,
  setConfigValue,
} from '../utils/config';

export const configCommand = new Command('config')
  .description('配置管理');

configCommand
  .command('list')
  .description('列出所有配置')
  .option('-g, --global', '仅显示全局配置')
  .option('-l, --local', '仅显示本地配置')
  .action(async (options) => {
    try {
      let globalConfig: Record<string, any> = {};
      let localConfig: Record<string, any> | null = null;

      if (!options.local) {
        globalConfig = await loadGlobalConfig();
      }

      if (!options.global) {
        localConfig = await loadLocalConfig();
      }

      console.log('');

      if (!options.local) {
        console.log('  全局配置:');
        if (Object.keys(globalConfig).length === 0) {
          console.log('    (无)');
        } else {
          for (const [key, value] of Object.entries(globalConfig)) {
            console.log(`    ${key} = ${formatValue(value)}`);
          }
        }
        console.log('');
      }

      if (!options.global) {
        console.log('  本地配置:');
        if (!localConfig || Object.keys(localConfig).length === 0) {
          console.log('    (无)');
        } else {
          for (const [key, value] of Object.entries(localConfig)) {
            console.log(`    ${key} = ${formatValue(value)}`);
          }
        }
        console.log('');
      }

    } catch (err: any) {
      logger.error(`获取配置失败: ${err.message}`);
      process.exit(1);
    }
  });

configCommand
  .command('get <key>')
  .description('获取配置项')
  .action(async (key) => {
    try {
      const value = await getConfigValue(key);
      if (value === undefined) {
        logger.warning(`配置项 "${key}" 不存在`);
      } else {
        console.log(`${key} = ${formatValue(value)}`);
      }
    } catch (err: any) {
      logger.error(`获取配置失败: ${err.message}`);
      process.exit(1);
    }
  });

configCommand
  .command('set <key> <value>')
  .description('设置配置项')
  .option('-g, --global', '设置为全局配置')
  .action(async (key, value, options) => {
    try {
      const parsedValue = parseValue(value);
      await setConfigValue(key, parsedValue, options.global);
      const scope = options.global ? '全局' : '本地';
      logger.success(`已设置${scope}配置: ${key} = ${formatValue(parsedValue)}`);
    } catch (err: any) {
      logger.error(`设置配置失败: ${err.message}`);
      process.exit(1);
    }
  });

configCommand
  .command('delete <key>')
  .description('删除配置项')
  .option('-g, --global', '删除全局配置')
  .action(async (key, options) => {
    try {
      if (options.global) {
        const config = await loadGlobalConfig();
        if (key in config) {
          delete config[key];
          await saveGlobalConfig(config);
          logger.success(`已删除全局配置: ${key}`);
        } else {
          logger.warning(`全局配置 "${key}" 不存在`);
        }
      } else {
        const config = await loadLocalConfig();
        if (config && key in config) {
          delete config[key];
          await saveLocalConfig(config);
          logger.success(`已删除本地配置: ${key}`);
        } else {
          logger.warning(`本地配置 "${key}" 不存在`);
        }
      }
    } catch (err: any) {
      logger.error(`删除配置失败: ${err.message}`);
      process.exit(1);
    }
  });

function parseValue(value: string): any {
  if (value === 'true') return true;
  if (value === 'false') return false;
  if (value === 'null') return null;
  if (value === 'undefined') return undefined;

  const num = Number(value);
  if (!isNaN(num) && value.trim() !== '') return num;

  try {
    return JSON.parse(value);
  } catch {
    return value;
  }
}

function formatValue(value: any): string {
  if (typeof value === 'string') {
    return value;
  }
  if (value === null) return 'null';
  if (value === undefined) return 'undefined';
  return JSON.stringify(value);
}
