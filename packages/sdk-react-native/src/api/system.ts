/**
 * 系统 API
 */

import { ISystemAPI, SystemInfo, DeviceInfo, WindowInfo } from '../types/api';
import { logger } from '../utils/logger';
import { bridge } from '../utils/bridge';
import { Dimensions, Platform, StatusBar } from 'react-native';

class SystemAPI implements ISystemAPI {
  private cachedSystemInfo?: SystemInfo;
  private cachedDeviceInfo?: DeviceInfo;
  private cachedWindowInfo?: WindowInfo;

  async getSystemInfo(): Promise<SystemInfo> {
    if (this.cachedSystemInfo) {
      return this.cachedSystemInfo;
    }

    try {
      if (bridge.isAvailable()) {
        const info = await bridge.call<SystemInfo>('getSystemInfo');
        this.cachedSystemInfo = info;
        return info;
      }
    } catch (error) {
      logger.warn('getSystemInfo from native failed, using fallback:', error);
    }

    const fallbackInfo = this.getFallbackSystemInfo();
    this.cachedSystemInfo = fallbackInfo;
    return fallbackInfo;
  }

  async getDeviceInfo(): Promise<DeviceInfo> {
    if (this.cachedDeviceInfo) {
      return this.cachedDeviceInfo;
    }

    try {
      if (bridge.isAvailable()) {
        const info = await bridge.call<DeviceInfo>('getDeviceInfo');
        this.cachedDeviceInfo = info;
        return info;
      }
    } catch (error) {
      logger.warn('getDeviceInfo from native failed, using fallback:', error);
    }

    const fallbackInfo = this.getFallbackDeviceInfo();
    this.cachedDeviceInfo = fallbackInfo;
    return fallbackInfo;
  }

  async getWindowInfo(): Promise<WindowInfo> {
    if (this.cachedWindowInfo) {
      return this.cachedWindowInfo;
    }

    try {
      if (bridge.isAvailable()) {
        const info = await bridge.call<WindowInfo>('getWindowInfo');
        this.cachedWindowInfo = info;
        return info;
      }
    } catch (error) {
      logger.warn('getWindowInfo from native failed, using fallback:', error);
    }

    const fallbackInfo = this.getFallbackWindowInfo();
    this.cachedWindowInfo = fallbackInfo;
    return fallbackInfo;
  }

  async getPixelRatio(): Promise<number> {
    try {
      const windowInfo = await this.getWindowInfo();
      return windowInfo.pixelRatio;
    } catch (error) {
      return Dimensions.get('window').scale;
    }
  }

  async getStatusBarHeight(): Promise<number> {
    try {
      const windowInfo = await this.getWindowInfo();
      return windowInfo.statusBarHeight;
    } catch (error) {
      return StatusBar.currentHeight || 0;
    }
  }

  async getNavigationBarHeight(): Promise<number> {
    try {
      const windowInfo = await this.getWindowInfo();
      return windowInfo.navigationBarHeight;
    } catch (error) {
      return Platform.OS === 'ios' ? 44 : 48;
    }
  }

  async getBrand(): Promise<string> {
    try {
      const deviceInfo = await this.getDeviceInfo();
      return deviceInfo.brand;
    } catch (error) {
      return Platform.OS === 'ios' ? 'Apple' : 'Android';
    }
  }

  async getPlatform(): Promise<string> {
    return Platform.OS;
  }

  async getLanguage(): Promise<string> {
    try {
      const systemInfo = await this.getSystemInfo();
      return systemInfo.language;
    } catch (error) {
      const locale = Platform.OS === 'ios' 
        ? require('react-native').NativeModules.SettingsManager?.settings?.AppleLocale 
        : require('react-native').NativeModules.I18nManager?.localeIdentifier;
      return locale || 'zh_CN';
    }
  }

  async getVersion(): Promise<string> {
    try {
      const systemInfo = await this.getSystemInfo();
      return systemInfo.version;
    } catch (error) {
      return Platform.OS === 'ios' 
        ? require('react-native').NativeModules.RNCoreAppVersion?.appVersion || '1.0.0'
        : require('react-native').NativeModules.BuildConfig?.VERSION_NAME || '1.0.0';
    }
  }

  clearCache(): void {
    this.cachedSystemInfo = undefined;
    this.cachedDeviceInfo = undefined;
    this.cachedWindowInfo = undefined;
  }

  private getFallbackSystemInfo(): SystemInfo {
    const { width, height } = Dimensions.get('window');
    return {
      brand: Platform.OS === 'ios' ? 'Apple' : 'Android',
      model: Platform.OS === 'ios' ? 'iPhone' : 'Android Device',
      platform: Platform.OS,
      system: Platform.OS === 'ios' ? 'iOS' : 'Android',
      version: Platform.OS === 'ios' ? '14.0' : '11.0',
      language: 'zh_CN',
      pixelRatio: Dimensions.get('window').scale,
      screenWidth: Dimensions.get('screen').width,
      screenHeight: Dimensions.get('screen').height,
      windowWidth: width,
      windowHeight: height,
      statusBarHeight: StatusBar.currentHeight || 0,
      navigationBarHeight: Platform.OS === 'ios' ? 44 : 48,
    };
  }

  private getFallbackDeviceInfo(): DeviceInfo {
    return {
      brand: Platform.OS === 'ios' ? 'Apple' : 'Android',
      model: Platform.OS === 'ios' ? 'iPhone' : 'Unknown',
      deviceType: Platform.OS === 'ios' ? 'phone' : 'phone',
      system: Platform.OS === 'ios' ? 'iOS' : 'Android',
    };
  }

  private getFallbackWindowInfo(): WindowInfo {
    const { width, height } = Dimensions.get('window');
    return {
      windowWidth: width,
      windowHeight: height,
      statusBarHeight: StatusBar.currentHeight || 0,
      navigationBarHeight: Platform.OS === 'ios' ? 44 : 48,
      screenWidth: Dimensions.get('screen').width,
      screenHeight: Dimensions.get('screen').height,
      pixelRatio: Dimensions.get('window').scale,
    };
  }
}

export const systemAPI = new SystemAPI();

export default systemAPI;
