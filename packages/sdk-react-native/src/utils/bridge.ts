/**
 * 桥接工具 - Native Module 调用封装
 */

import { NativeModules, Platform } from 'react-native';

const { MicroAppModule } = NativeModules;

export interface BridgeResult<T = any> {
  success: boolean;
  data?: T;
  error?: BridgeError;
}

export interface BridgeError {
  code: string;
  message: string;
  details?: any;
}

class Bridge {
  private nativeModule: any;
  private platform: string;

  constructor() {
    this.nativeModule = MicroAppModule;
    this.platform = Platform.OS;
  }

  /**
   * 调用原生模块方法
   */
  async call<T = any>(method: string, ...args: any[]): Promise<T> {
    if (!this.nativeModule) {
      throw new Error(`MicroAppModule is not available on ${this.platform}`);
    }

    if (typeof this.nativeModule[method] !== 'function') {
      throw new Error(`Method ${method} does not exist on MicroAppModule`);
    }

    try {
      const result = await this.nativeModule[method](...args);
      return result as T;
    } catch (error: any) {
      throw this.normalizeError(error);
    }
  }

  /**
   * 调用原生模块方法 (同步)
   */
  callSync<T = any>(method: string, ...args: any[]): T {
    if (!this.nativeModule) {
      throw new Error(`MicroAppModule is not available on ${this.platform}`);
    }

    if (typeof this.nativeModule[method] !== 'function') {
      throw new Error(`Method ${method} does not exist on MicroAppModule`);
    }

    try {
      return this.nativeModule[method](...args);
    } catch (error: any) {
      throw this.normalizeError(error);
    }
  }

  /**
   * 调用原生模块方法，带结果包装
   */
  async invoke<T = any>(method: string, ...args: any[]): Promise<BridgeResult<T>> {
    try {
      const data = await this.call<T>(method, ...args);
      return { success: true, data };
    } catch (error: any) {
      return { success: false, error: this.normalizeError(error) };
    }
  }

  /**
   * 规范化错误
   */
  private normalizeError(error: any): BridgeError {
    if (typeof error === 'object' && error !== null) {
      return {
        code: error.code || 'UNKNOWN_ERROR',
        message: error.message || error.msg || String(error),
        details: error.details || null,
      };
    }
    return {
      code: 'UNKNOWN_ERROR',
      message: String(error),
      details: null,
    };
  }

  /**
   * 检查原生模块是否可用
   */
  isAvailable(): boolean {
    return !!this.nativeModule;
  }

  /**
   * 获取当前平台
   */
  getPlatform(): string {
    return this.platform;
  }

  /**
   * 添加原生事件监听
   */
  addListener(eventName: string, callback: (data: any) => void): () => void {
    const { NativeEventEmitter } = require('react-native');
    const eventEmitter = new NativeEventEmitter(this.nativeModule);
    const subscription = eventEmitter.addListener(eventName, callback);
    
    return () => subscription.remove();
  }
}

export const bridge = new Bridge();

export default bridge;
