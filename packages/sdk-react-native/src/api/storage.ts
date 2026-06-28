/**
 * 存储 API
 */

import AsyncStorage from '@react-native-async-storage/async-storage';
import { IStorageAPI } from '../types/api';
import { logger } from '../utils/logger';

const STORAGE_PREFIX = '@MicroAppSDK:';

class StorageAPI implements IStorageAPI {
  private appletId?: string;

  setAppletId(appletId: string): void {
    this.appletId = appletId;
  }

  clearAppletId(): void {
    this.appletId = undefined;
  }

  private getKey(key: string): string {
    return this.appletId 
      ? `${STORAGE_PREFIX}${this.appletId}:${key}` 
      : `${STORAGE_PREFIX}${key}`;
  }

  async get<T = any>(key: string): Promise<T | null> {
    try {
      const value = await AsyncStorage.getItem(this.getKey(key));
      if (value === null) return null;
      
      const parsed = JSON.parse(value);
      if (parsed && typeof parsed === 'object' && 'expires' in parsed) {
        if (parsed.expires && Date.now() > parsed.expires) {
          await this.remove(key);
          return null;
        }
        return parsed.value as T;
      }
      return parsed as T;
    } catch (error) {
      logger.error('Storage.get error:', key, error);
      return null;
    }
  }

  async set<T = any>(key: string, value: T): Promise<void> {
    try {
      const stringValue = JSON.stringify(value);
      await AsyncStorage.setItem(this.getKey(key), stringValue);
      logger.debug('Storage.set:', key);
    } catch (error) {
      logger.error('Storage.set error:', key, error);
      throw error;
    }
  }

  async setWithExpiry<T = any>(key: string, value: T, expiresIn: number): Promise<void> {
    try {
      const data = {
        value,
        timestamp: Date.now(),
        expires: Date.now() + expiresIn,
      };
      await AsyncStorage.setItem(this.getKey(key), JSON.stringify(data));
    } catch (error) {
      logger.error('Storage.setWithExpiry error:', key, error);
      throw error;
    }
  }

  async remove(key: string): Promise<void> {
    try {
      await AsyncStorage.removeItem(this.getKey(key));
      logger.debug('Storage.remove:', key);
    } catch (error) {
      logger.error('Storage.remove error:', key, error);
      throw error;
    }
  }

  async clear(): Promise<void> {
    try {
      if (this.appletId) {
        const keys = await AsyncStorage.getAllKeys();
        const appletKeys = keys.filter(key => key.startsWith(`${STORAGE_PREFIX}${this.appletId}:`));
        if (appletKeys.length > 0) {
          await AsyncStorage.multiRemove(appletKeys);
        }
      }
      logger.debug('Storage.clear');
    } catch (error) {
      logger.error('Storage.clear error:', error);
      throw error;
    }
  }

  async getAllKeys(): Promise<string[]> {
    try {
      const allKeys = await AsyncStorage.getAllKeys();
      const prefix = this.appletId 
        ? `${STORAGE_PREFIX}${this.appletId}:` 
        : STORAGE_PREFIX;
      
      return allKeys
        .filter(key => key.startsWith(prefix))
        .map(key => key.replace(prefix, ''));
    } catch (error) {
      logger.error('Storage.getAllKeys error:', error);
      return [];
    }
  }

  async multiGet<T = any>(keys: string[]): Promise<Record<string, T>> {
    try {
      const fullKeys = keys.map(key => this.getKey(key));
      const pairs = await AsyncStorage.multiGet(fullKeys);
      
      const result: Record<string, T> = {};
      pairs.forEach(([fullKey, value], index) => {
        const key = keys[index];
        if (value !== null) {
          result[key] = JSON.parse(value);
        }
      });
      
      return result;
    } catch (error) {
      logger.error('Storage.multiGet error:', keys, error);
      throw error;
    }
  }

  async multiSet(items: Array<[string, any]>): Promise<void> {
    try {
      const pairs: Array<[string, string]> = items.map(([key, value]) => [
        this.getKey(key),
        JSON.stringify(value),
      ]);
      await AsyncStorage.multiSet(pairs);
      logger.debug('Storage.multiSet:', items.length, 'items');
    } catch (error) {
      logger.error('Storage.multiSet error:', error);
      throw error;
    }
  }

  async multiRemove(keys: string[]): Promise<void> {
    try {
      const fullKeys = keys.map(key => this.getKey(key));
      await AsyncStorage.multiRemove(fullKeys);
      logger.debug('Storage.multiRemove:', keys.length, 'items');
    } catch (error) {
      logger.error('Storage.multiRemove error:', error);
      throw error;
    }
  }
}

export const storageAPI = new StorageAPI();

export default storageAPI;
