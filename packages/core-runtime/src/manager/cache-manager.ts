/**
 * Cache Manager
 * 
 * Handles caching strategies for mini-program resources
 */

import { Logger } from '../utils/logger';

export class CacheManager {
  private logger: Logger;
  private cache: Map<string, { data: any; timestamp: number; ttl: number }> = new Map();

  constructor() {
    this.logger = Logger.getInstance();
  }

  async set(key: string, data: any, ttl: number = 3600000): Promise<void> {
    this.logger.debug('Setting cache:', { key, ttl });
    this.cache.set(key, { data, timestamp: Date.now(), ttl });
  }

  async get(key: string): Promise<any | null> {
    this.logger.debug('Getting cache:', key);
    const cached = this.cache.get(key);
    if (!cached) return null;
    
    if (Date.now() - cached.timestamp > cached.ttl) {
      this.cache.delete(key);
      return null;
    }
    
    return cached.data;
  }

  async clear(): Promise<void> {
    this.logger.info('Clearing cache');
    this.cache.clear();
  }
}