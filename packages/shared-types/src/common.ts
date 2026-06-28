/**
 * Common type definitions used across the system
 */

export interface BaseEntity {
  id: string;
  createdAt: Date;
  updatedAt: Date;
}

export interface Timestamps {
  createdAt: Date;
  updatedAt: Date;
}

export type SortOrder = 'asc' | 'desc';

export interface FileReference {
  url: string;
  filename: string;
  size: number;
  mimeType: string;
  uploadedAt: Date;
}

export interface ImageReference extends FileReference {
  width: number;
  height: number;
  thumbnail?: string;
}

export interface Coordinate {
  latitude: number;
  longitude: number;
}

export interface DeviceInfo {
  platform: string;
  osVersion: string;
  appVersion: string;
  sdkVersion: string;
  deviceModel: string;
  screenResolution: string;
  networkType: string;
  language: string;
  timezone: string;
}

export interface NetworkConfig {
  baseUrl: string;
  timeout: number;
  retryCount: number;
  retryDelay: number;
}

export interface CacheConfig {
  maxAge: number;
  maxSize: number;
  strategy: 'memory' | 'disk' | 'both';
}

export interface StorageConfig {
  maxSize: number;
  quota: number;
  persistent: boolean;
}

export interface EventListener {
  event: string;
  callback: (data: any) => void;
  once?: boolean;
}

export type Environment = 'development' | 'test' | 'staging' | 'production';

export interface Config {
  env: Environment;
  debug: boolean;
  logLevel: LogLevel;
  version: string;
}

export type Result<T, E = Error> = {
  success: true;
  data: T;
} | {
  success: false;
  error: E;
};