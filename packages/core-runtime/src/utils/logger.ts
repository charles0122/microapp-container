/**
 * Logger Utility
 * 
 * Provides centralized logging for the SDK
 */

import { LogLevel } from '@microapp/shared-types';

export class Logger {
  private static instance: Logger;
  private level: LogLevel = 'info';

  static getInstance(): Logger {
    if (!Logger.instance) {
      Logger.instance = new Logger();
    }
    return Logger.instance;
  }

  setLevel(level: LogLevel): void {
    this.level = level;
  }

  error(message: string, ...args: any[]): void {
    if (this.level === 'error' || this.level === 'warn' || this.level === 'info' || this.level === 'debug') {
      console.error(`[ERROR] ${message}`, ...args);
    }
  }

  warn(message: string, ...args: any[]): void {
    if (this.level === 'warn' || this.level === 'info' || this.level === 'debug') {
      console.warn(`[WARN] ${message}`, ...args);
    }
  }

  info(message: string, ...args: any[]): void {
    if (this.level === 'info' || this.level === 'debug') {
      console.info(`[INFO] ${message}`, ...args);
    }
  }

  debug(message: string, ...args: any[]): void {
    if (this.level === 'debug') {
      console.debug(`[DEBUG] ${message}`, ...args);
    }
  }
}