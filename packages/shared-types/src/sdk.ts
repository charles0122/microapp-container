/**
 * SDK related type definitions
 */

export type LogLevel = 'error' | 'warn' | 'info' | 'debug';

export type SDKPlatform = 'ios' | 'android' | 'flutter' | 'react-native' | 'kmp' | 'web';

export interface SDKConfig {
  appId: string;
  appSecret: string;
  serverUrl: string;
  platform: SDKPlatform;
  debug?: boolean;
  logLevel?: LogLevel;
  timeout?: number;
  maxConcurrentApplets?: number;
}

export interface LaunchOptions {
  appletId: string;
  version?: string;
  query?: Record<string, string>;
  scene?: number;
  preloaded?: boolean;
}

export interface AppletInfo {
  id: string;
  name: string;
  version: string;
  icon: string;
  description: string;
  status: string;
}

export interface SDKState {
  initialized: boolean;
  currentApplet?: AppletInfo;
  installedApplets: AppletInfo[];
  cachedPackages: Record<string, PackageInfo>;
}

export interface SDKEvent {
  type: SDKEventType;
  data?: any;
  timestamp: Date;
}

export type SDKEventType =
  | 'initialized'
  | 'applet_launched'
  | 'applet_closed'
  | 'applet_error'
  | 'applet_preloaded'
  | 'cache_cleared'
  | 'network_error'
  | 'auth_failed';

export interface SDKPerformanceMetrics {
  launchTime: number;
  renderTime: number;
  memoryUsage: number;
  cpuUsage: number;
  networkLatency: number;
}

export interface SDKCapability {
  name: string;
  version: string;
  supported: boolean;
  permissions?: string[];
}