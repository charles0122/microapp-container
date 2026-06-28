import * as path from 'path';
import * as os from 'os';
import {
  readJsonFile,
  writeJsonFile,
  fileExists,
  ensureDir,
  readJsonFileSync,
  writeJsonFileSync,
  fileExistsSync,
} from './file';
import { CliConfig, AppConfig } from '../types';

const GLOBAL_CONFIG_DIR = path.join(os.homedir(), '.microapp');
const GLOBAL_CONFIG_FILE = path.join(GLOBAL_CONFIG_DIR, 'config.json');
const LOCAL_CONFIG_FILE = 'microapp.config.json';

export async function loadGlobalConfig(): Promise<CliConfig> {
  await ensureDir(GLOBAL_CONFIG_DIR);
  if (await fileExists(GLOBAL_CONFIG_FILE)) {
    return readJsonFile<CliConfig>(GLOBAL_CONFIG_FILE);
  }
  return {};
}

export function loadGlobalConfigSync(): CliConfig {
  if (fileExistsSync(GLOBAL_CONFIG_FILE)) {
    return readJsonFileSync<CliConfig>(GLOBAL_CONFIG_FILE);
  }
  return {};
}

export async function saveGlobalConfig(config: CliConfig): Promise<void> {
  await ensureDir(GLOBAL_CONFIG_DIR);
  await writeJsonFile(GLOBAL_CONFIG_FILE, config);
}

export function saveGlobalConfigSync(config: CliConfig): void {
  const fs = require('fs-extra');
  fs.ensureDirSync(GLOBAL_CONFIG_DIR);
  writeJsonFileSync(GLOBAL_CONFIG_FILE, config);
}

export async function loadLocalConfig(cwd: string = process.cwd()): Promise<CliConfig | null> {
  const configPath = path.join(cwd, LOCAL_CONFIG_FILE);
  if (await fileExists(configPath)) {
    return readJsonFile<CliConfig>(configPath);
  }
  return null;
}

export function loadLocalConfigSync(cwd: string = process.cwd()): CliConfig | null {
  const configPath = path.join(cwd, LOCAL_CONFIG_FILE);
  if (fileExistsSync(configPath)) {
    return readJsonFileSync<CliConfig>(configPath);
  }
  return null;
}

export async function saveLocalConfig(config: CliConfig, cwd: string = process.cwd()): Promise<void> {
  const configPath = path.join(cwd, LOCAL_CONFIG_FILE);
  await writeJsonFile(configPath, config);
}

export async function loadAppConfig(sourceDir: string): Promise<AppConfig> {
  const appJsonPath = path.join(sourceDir, 'app.json');
  if (await fileExists(appJsonPath)) {
    return readJsonFile<AppConfig>(appJsonPath);
  }
  throw new Error(`app.json not found in ${sourceDir}`);
}

export function loadAppConfigSync(sourceDir: string): AppConfig {
  const appJsonPath = path.join(sourceDir, 'app.json');
  if (fileExistsSync(appJsonPath)) {
    return readJsonFileSync<AppConfig>(appJsonPath);
  }
  throw new Error(`app.json not found in ${sourceDir}`);
}

export async function getConfigValue(key: string): Promise<any> {
  const globalConfig = await loadGlobalConfig();
  const localConfig = await loadLocalConfig();

  if (localConfig && key in localConfig) {
    return localConfig[key];
  }
  if (key in globalConfig) {
    return globalConfig[key];
  }
  return undefined;
}

export async function setConfigValue(key: string, value: any, global: boolean = false): Promise<void> {
  if (global) {
    const config = await loadGlobalConfig();
    config[key] = value;
    await saveGlobalConfig(config);
  } else {
    const config = (await loadLocalConfig()) || {};
    config[key] = value;
    await saveLocalConfig(config);
  }
}

export function getDefaultConfig(): CliConfig {
  return {
    outputDir: 'dist',
    sourceDir: 'src',
    devServer: {
      port: 3000,
      host: 'localhost',
    },
  };
}

export function mergeConfig(...configs: Partial<CliConfig>[]): CliConfig {
  return Object.assign({}, ...configs);
}
