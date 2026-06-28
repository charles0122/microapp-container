/**
 * useStorage Hook - 存储操作 Hook
 */

import { useCallback, useEffect } from 'react';
import { storageAPI } from '../api/storage';
import { logger } from '../utils/logger';

interface UseStorageResult {
  getItem: <T = any>(key: string) => Promise<T | null>;
  setItem: <T = any>(key: string, value: T) => Promise<void>;
  setItemWithExpiry: <T = any>(key: string, value: T, expiresIn: number) => Promise<void>;
  removeItem: (key: string) => Promise<void>;
  clear: () => Promise<void>;
  getAllKeys: () => Promise<string[]>;
}

export function useStorage(appletId: string): UseStorageResult {
  useEffect(() => {
    storageAPI.setAppletId(appletId);
    logger.debug('useStorage: appletId set', appletId);

    return () => {
      storageAPI.clearAppletId();
      logger.debug('useStorage: appletId cleared');
    };
  }, [appletId]);

  const getItem = useCallback(async <T = any>(key: string): Promise<T | null> => {
    try {
      return await storageAPI.get<T>(key);
    } catch (error) {
      logger.error('useStorage.getItem error:', key, error);
      return null;
    }
  }, []);

  const setItem = useCallback(async <T = any>(key: string, value: T): Promise<void> => {
    try {
      await storageAPI.set(key, value);
    } catch (error) {
      logger.error('useStorage.setItem error:', key, error);
      throw error;
    }
  }, []);

  const setItemWithExpiry = useCallback(async <T = any>(
    key: string, 
    value: T, 
    expiresIn: number
  ): Promise<void> => {
    try {
      await storageAPI.setWithExpiry(key, value, expiresIn);
    } catch (error) {
      logger.error('useStorage.setItemWithExpiry error:', key, error);
      throw error;
    }
  }, []);

  const removeItem = useCallback(async (key: string): Promise<void> => {
    try {
      await storageAPI.remove(key);
    } catch (error) {
      logger.error('useStorage.removeItem error:', key, error);
      throw error;
    }
  }, []);

  const clear = useCallback(async (): Promise<void> => {
    try {
      await storageAPI.clear();
    } catch (error) {
      logger.error('useStorage.clear error:', error);
      throw error;
    }
  }, []);

  const getAllKeys = useCallback(async (): Promise<string[]> => {
    try {
      return await storageAPI.getAllKeys();
    } catch (error) {
      logger.error('useStorage.getAllKeys error:', error);
      return [];
    }
  }, []);

  return {
    getItem,
    setItem,
    setItemWithExpiry,
    removeItem,
    clear,
    getAllKeys,
  };
}

export default useStorage;
