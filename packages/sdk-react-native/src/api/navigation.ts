/**
 * 导航 API
 */

import { INavigationAPI } from '../types/api';
import { logger } from '../utils/logger';
import { bridge } from '../utils/bridge';

class NavigationAPI implements INavigationAPI {
  private currentPage: string = '/pages/index/index';
  private pageStack: string[] = [];

  async navigateTo(url: string, params?: Record<string, string>): Promise<void> {
    try {
      const fullUrl = this.buildUrl(url, params);
      
      if (bridge.isAvailable()) {
        await bridge.call('navigateTo', fullUrl);
      }
      
      this.pageStack.push(fullUrl);
      this.currentPage = fullUrl;
      logger.info('navigateTo:', fullUrl);
    } catch (error) {
      logger.error('navigateTo error:', error);
      throw error;
    }
  }

  async redirectTo(url: string, params?: Record<string, string>): Promise<void> {
    try {
      const fullUrl = this.buildUrl(url, params);
      
      if (bridge.isAvailable()) {
        await bridge.call('redirectTo', fullUrl);
      }
      
      if (this.pageStack.length > 0) {
        this.pageStack.pop();
      }
      this.pageStack.push(fullUrl);
      this.currentPage = fullUrl;
      logger.info('redirectTo:', fullUrl);
    } catch (error) {
      logger.error('redirectTo error:', error);
      throw error;
    }
  }

  async navigateBack(delta: number = 1): Promise<void> {
    try {
      if (bridge.isAvailable()) {
        await bridge.call('navigateBack', delta);
      }
      
      for (let i = 0; i < delta && this.pageStack.length > 0; i++) {
        this.pageStack.pop();
      }
      
      this.currentPage = this.pageStack.length > 0 
        ? this.pageStack[this.pageStack.length - 1] 
        : '/pages/index/index';
      
      logger.info('navigateBack, delta:', delta, 'currentPage:', this.currentPage);
    } catch (error) {
      logger.error('navigateBack error:', error);
      throw error;
    }
  }

  async switchTab(url: string): Promise<void> {
    try {
      if (bridge.isAvailable()) {
        await bridge.call('switchTab', url);
      }
      
      this.pageStack = [url];
      this.currentPage = url;
      logger.info('switchTab:', url);
    } catch (error) {
      logger.error('switchTab error:', error);
      throw error;
    }
  }

  async reLaunch(url: string, params?: Record<string, string>): Promise<void> {
    try {
      const fullUrl = this.buildUrl(url, params);
      
      if (bridge.isAvailable()) {
        await bridge.call('reLaunch', fullUrl);
      }
      
      this.pageStack = [fullUrl];
      this.currentPage = fullUrl;
      logger.info('reLaunch:', fullUrl);
    } catch (error) {
      logger.error('reLaunch error:', error);
      throw error;
    }
  }

  async getCurrentPage(): Promise<string> {
    try {
      if (bridge.isAvailable()) {
        const page = await bridge.call<string>('getCurrentPage');
        this.currentPage = page;
        return page;
      }
      return this.currentPage;
    } catch (error) {
      logger.error('getCurrentPage error:', error);
      return this.currentPage;
    }
  }

  private buildUrl(url: string, params?: Record<string, string>): string {
    if (!params || Object.keys(params).length === 0) {
      return url;
    }
    
    const queryString = Object.entries(params)
      .map(([key, value]) => `${encodeURIComponent(key)}=${encodeURIComponent(value)}`)
      .join('&');
    
    return `${url}${url.includes('?') ? '&' : '?'}${queryString}`;
  }

  getPageStack(): string[] {
    return [...this.pageStack];
  }

  clearPageStack(): void {
    this.pageStack = [];
  }
}

export const navigationAPI = new NavigationAPI();

export default navigationAPI;
