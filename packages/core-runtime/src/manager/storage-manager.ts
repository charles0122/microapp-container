/**
 * Storage Manager
 * 
 * Handles local storage for mini-programs
 */

import { Logger } from '../utils/logger';

export class StorageManager {
  private logger: Logger;
  private storage: Map<string, any> = new Map();

  constructor() {
    this.logger = Logger.getInstance();
  }

  async setItem(key: string, value: any): Promise<void> {
    this.logger.debug('Setting storage item:', { key, value });
    this.storage.set(key, value);
  }

  async getItem(key: string): Promise<any> {
    this.logger.debug('Getting storage item:', key);
    return this.storage.get(key);
  }

  async removeItem(key: string): Promise<void> {
    this.logger.debug('Removing storage item:', key);
    this.storage.delete(key);
  }

  async clear(): Promise<void> {
    this.logger.info('Clearing storage');
    this.storage.clear();
  }
}