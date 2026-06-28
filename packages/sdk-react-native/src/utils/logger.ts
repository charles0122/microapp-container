/**
 * 日志工具
 */

import { LogLevel, LogConfig } from '../types/api';

class Logger {
  private config: LogConfig = {
    level: LogLevel.INFO,
    enable: true,
    tag: 'MicroAppSDK',
    maxCacheSize: 1000,
  };

  private logCache: Array<{ level: LogLevel; tag: string; message: any; timestamp: number }> = [];
  private levelPriority: Record<LogLevel, number> = {
    [LogLevel.DEBUG]: 0,
    [LogLevel.INFO]: 1,
    [LogLevel.WARN]: 2,
    [LogLevel.ERROR]: 3,
  };

  configure(config: Partial<LogConfig>): void {
    this.config = { ...this.config, ...config };
  }

  private shouldLog(level: LogLevel): boolean {
    if (!this.config.enable) return false;
    const currentLevelPriority = this.levelPriority[this.config.level];
    const messageLevelPriority = this.levelPriority[level];
    return messageLevelPriority >= currentLevelPriority;
  }

  private formatMessage(level: LogLevel, tag: string, message: any, ...args: any[]): string {
    const timestamp = new Date().toISOString();
    const formattedMessage = typeof message === 'object' 
      ? JSON.stringify(message, null, 2) 
      : message;
    const formattedArgs = args.length > 0 
      ? ' ' + args.map(arg => typeof arg === 'object' ? JSON.stringify(arg) : arg).join(' ') 
      : '';
    return `[${timestamp}] [${level.toUpperCase()}] [${tag}] ${formattedMessage}${formattedArgs}`;
  }

  private addToCache(level: LogLevel, tag: string, message: any): void {
    this.logCache.push({
      level,
      tag,
      message,
      timestamp: Date.now(),
    });
    
    if (this.config.maxCacheSize && this.logCache.length > this.config.maxCacheSize) {
      this.logCache.shift();
    }
  }

  debug(message: any, ...args: any[]): void {
    if (!this.shouldLog(LogLevel.DEBUG)) return;
    const formattedMessage = this.formatMessage(LogLevel.DEBUG, this.config.tag || 'MicroAppSDK', message, ...args);
    this.addToCache(LogLevel.DEBUG, this.config.tag || 'MicroAppSDK', message);
    if (__DEV__) {
      console.debug(formattedMessage);
    }
  }

  info(message: any, ...args: any[]): void {
    if (!this.shouldLog(LogLevel.INFO)) return;
    const formattedMessage = this.formatMessage(LogLevel.INFO, this.config.tag || 'MicroAppSDK', message, ...args);
    this.addToCache(LogLevel.INFO, this.config.tag || 'MicroAppSDK', message);
    console.info(formattedMessage);
  }

  warn(message: any, ...args: any[]): void {
    if (!this.shouldLog(LogLevel.WARN)) return;
    const formattedMessage = this.formatMessage(LogLevel.WARN, this.config.tag || 'MicroAppSDK', message, ...args);
    this.addToCache(LogLevel.WARN, this.config.tag || 'MicroAppSDK', message);
    console.warn(formattedMessage);
  }

  error(message: any, ...args: any[]): void {
    if (!this.shouldLog(LogLevel.ERROR)) return;
    const formattedMessage = this.formatMessage(LogLevel.ERROR, this.config.tag || 'MicroAppSDK', message, ...args);
    this.addToCache(LogLevel.ERROR, this.config.tag || 'MicroAppSDK', message);
    console.error(formattedMessage);
  }

  getLogs(): Array<{ level: LogLevel; tag: string; message: any; timestamp: number }> {
    return [...this.logCache];
  }

  clearLogs(): void {
    this.logCache = [];
  }

  setLevel(level: LogLevel): void {
    this.config.level = level;
  }

  setEnable(enable: boolean): void {
    this.config.enable = enable;
  }

  setTag(tag: string): void {
    this.config.tag = tag;
  }
}

export const logger = new Logger();

export default logger;
