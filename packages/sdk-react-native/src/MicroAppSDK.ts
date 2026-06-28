/**
 * MicroAppSDK - 小程序容器 SDK 入口类
 */

import { 
  SDKConfig, 
  AppletInfo, 
  AppletStatus, 
  LaunchOptions,
  AppletError,
} from './types/applet';
import { bridge } from './utils/bridge';
import { logger } from './utils/logger';
import { storageAPI } from './api/storage';
import { uiAction } from './api/ui';
import { navigationAPI } from './api/navigation';
import { systemAPI } from './api/system';
import { networkAPI } from './api/network';

class MicroAppSDKClass {
  private static instance: MicroAppSDKClass;
  private initialized: boolean = false;
  private config: SDKConfig | null = null;
  private currentApplet: AppletInfo | null = null;
  private preloadCache: Set<string> = new Set();

  private constructor() {}

  static getInstance(): MicroAppSDKClass {
    if (!MicroAppSDKClass.instance) {
      MicroAppSDKClass.instance = new MicroAppSDKClass();
    }
    return MicroAppSDKClass.instance;
  }

  /**
   * 初始化 SDK
   */
  async init(config: SDKConfig): Promise<void> {
    if (this.initialized) {
      logger.warn('MicroAppSDK is already initialized');
      return;
    }

    if (!config.appId || !config.appSecret || !config.serverUrl) {
      throw new Error('Invalid SDK config: appId, appSecret, and serverUrl are required');
    }

    this.config = {
      debug: false,
      env: 'production',
      timeout: 30000,
      ...config,
    };

    logger.configure({
      level: this.config.debug ? 'debug' : 'info',
      enable: true,
      tag: 'MicroAppSDK',
    });

    try {
      if (bridge.isAvailable()) {
        await bridge.call('initSDK', this.config);
        logger.info('MicroAppSDK initialized with native module');
      } else {
        logger.info('MicroAppSDK initialized in standalone mode (no native module)');
      }

      this.initialized = true;
      logger.info('MicroAppSDK.init success:', this.config.appId);
    } catch (error: any) {
      logger.error('MicroAppSDK.init failed:', error);
      throw error;
    }
  }

  /**
   * 启动小程序
   */
  async launchApplet(appletId: string, options?: LaunchOptions): Promise<AppletInfo> {
    if (!this.initialized) {
      throw new Error('MicroAppSDK is not initialized. Call init() first.');
    }

    if (!appletId) {
      throw new Error('appletId is required');
    }

    logger.info('MicroAppSDK.launchApplet:', appletId, options);

    try {
      const launchOptions = {
        page: options?.page || 'pages/index/index',
        query: options?.query || {},
        scene: options?.scene || 'default',
        referrerInfo: options?.referrerInfo || {},
        extraData: options?.extraData || {},
      };

      let appletInfo: AppletInfo;

      if (bridge.isAvailable()) {
        appletInfo = await bridge.call<AppletInfo>('launchApplet', appletId, launchOptions);
      } else {
        appletInfo = {
          id: appletId,
          name: `Applet_${appletId}`,
          version: '1.0.0',
          status: AppletStatus.RUNNING,
          launchOptions,
        };
      }

      this.currentApplet = appletInfo;
      this.preloadCache.delete(appletId);
      
      return appletInfo;
    } catch (error: any) {
      const appletError: AppletError = {
        code: error.code || 'LAUNCH_ERROR',
        message: error.message || `Failed to launch applet: ${appletId}`,
        details: error,
      };
      logger.error('MicroAppSDK.launchApplet error:', appletError);
      throw appletError;
    }
  }

  /**
   * 关闭当前小程序
   */
  async closeApplet(): Promise<void> {
    logger.info('MicroAppSDK.closeApplet');

    try {
      if (bridge.isAvailable()) {
        await bridge.call('closeApplet');
      }

      if (this.currentApplet) {
        this.currentApplet.status = AppletStatus.CLOSED;
      }

      this.currentApplet = null;
    } catch (error: any) {
      logger.error('MicroAppSDK.closeApplet error:', error);
      throw error;
    }
  }

  /**
   * 预加载小程序
   */
  async preloadApplet(appletId: string): Promise<void> {
    if (!this.initialized) {
      throw new Error('MicroAppSDK is not initialized. Call init() first.');
    }

    if (this.preloadCache.has(appletId)) {
      logger.debug('MicroAppSDK.preloadApplet: already preloaded', appletId);
      return;
    }

    logger.info('MicroAppSDK.preloadApplet:', appletId);

    try {
      if (bridge.isAvailable()) {
        await bridge.call('preloadApplet', appletId);
      }

      this.preloadCache.add(appletId);
    } catch (error: any) {
      logger.warn('MicroAppSDK.preloadApplet error:', error);
    }
  }

  /**
   * 清除缓存
   */
  async clearCache(): Promise<void> {
    logger.info('MicroAppSDK.clearCache');

    try {
      if (bridge.isAvailable()) {
        await bridge.call('clearCache');
      }

      this.preloadCache.clear();
      await storageAPI.clear();
      
      logger.info('MicroAppSDK.clearCache success');
    } catch (error: any) {
      logger.error('MicroAppSDK.clearCache error:', error);
      throw error;
    }
  }

  /**
   * 获取当前小程序信息
   */
  getCurrentApplet(): AppletInfo | null {
    return this.currentApplet;
  }

  /**
   * 检查 SDK 是否已初始化
   */
  isInitialized(): boolean {
    return this.initialized;
  }

  /**
   * 获取 SDK 配置
   */
  getConfig(): SDKConfig | null {
    return this.config;
  }

  /**
   * 获取存储 API
   */
  getStorageAPI() {
    return storageAPI;
  }

  /**
   * 获取 UI API
   */
  getUIAction() {
    return uiAction;
  }

  /**
   * 获取导航 API
   */
  getNavigationAPI() {
    return navigationAPI;
  }

  /**
   * 获取系统 API
   */
  getSystemAPI() {
    return systemAPI;
  }

  /**
   * 获取网络 API
   */
  getNetworkAPI() {
    return networkAPI;
  }
}

export const MicroAppSDK = MicroAppSDKClass.getInstance();

export default MicroAppSDK;
