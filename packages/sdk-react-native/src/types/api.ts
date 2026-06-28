/**
 * API 类型定义
 */

/** 存储API */
export interface IStorageAPI {
  get<T = any>(key: string): Promise<T | null>;
  set<T = any>(key: string, value: T): Promise<void>;
  remove(key: string): Promise<void>;
  clear(): Promise<void>;
  getAllKeys(): Promise<string[]>;
  multiGet<T = any>(keys: string[]): Promise<Record<string, T>>;
  multiSet(items: Array<[string, any]>): Promise<void>;
  multiRemove(keys: string[]): Promise<void>;
}

/** UI API */
export interface IUIAction {
  /** 显示加载 */
  showLoading(title?: string, mask?: boolean): void;
  /** 隐藏加载 */
  hideLoading(): void;
  /** 显示Toast */
  showToast(title: string, icon?: 'success' | 'error' | 'loading' | 'none', duration?: number): void;
  /** 显示模态对话框 */
  showModal(options: ModalOptions): Promise<ModalResult>;
  /** 显示操作菜单 */
  showActionSheet(options: ActionSheetOptions): Promise<ActionSheetResult>;
}

export interface ModalOptions {
  title?: string;
  content?: string;
  confirmText?: string;
  cancelText?: string;
  showCancel?: boolean;
}

export interface ModalResult {
  confirm: boolean;
  cancel: boolean;
}

export interface ActionSheetOptions {
  itemList: string[];
  itemColor?: string;
  alertText?: string;
}

export interface ActionSheetResult {
  tapIndex: number;
  errMsg: string;
}

/** 导航API */
export interface INavigationAPI {
  /** 跳转页面 */
  navigateTo(url: string, params?: Record<string, string>): Promise<void>;
  /** 重定向 */
  redirectTo(url: string, params?: Record<string, string>): Promise<void>;
  /** 返回 */
  navigateBack(delta?: number): Promise<void>;
  /** 切换到Tab */
  switchTab(url: string): Promise<void>;
  /** 重新启动到指定页面 */
  reLaunch(url: string, params?: Record<string, string>): Promise<void>;
  /** 获取当前页面路径 */
  getCurrentPage(): Promise<string>;
}

/** 系统API */
export interface ISystemAPI {
  /** 获取系统信息 */
  getSystemInfo(): Promise<SystemInfo>;
  /** 获取设备信息 */
  getDeviceInfo(): Promise<DeviceInfo>;
  /** 获取窗口信息 */
  getWindowInfo(): Promise<WindowInfo>;
  /** 获取屏幕密度 */
  getPixelRatio(): Promise<number>;
  /** 获取状态栏高度 */
  getStatusBarHeight(): Promise<number>;
  /** 获取导航栏高度 */
  getNavigationBarHeight(): Promise<number>;
  /** 获取品牌 */
  getBrand(): Promise<string>;
  /** 获取平台 */
  getPlatform(): Promise<string>;
  /** 获取语言 */
  getLanguage(): Promise<string>;
  /** 获取版本 */
  getVersion(): Promise<string>;
}

export interface SystemInfo {
  brand: string;
  model: string;
  platform: string;
  system: string;
  version: string;
  language: string;
  pixelRatio: number;
  screenWidth: number;
  screenHeight: number;
  windowWidth: number;
  windowHeight: number;
  statusBarHeight: number;
  navigationBarHeight: number;
}

export interface DeviceInfo {
  brand: string;
  model: string;
  deviceType: string;
  system: string;
}

export interface WindowInfo {
  windowWidth: number;
  windowHeight: number;
  statusBarHeight: number;
  navigationBarHeight: number;
  screenWidth: number;
  screenHeight: number;
  pixelRatio: number;
}

/** 网络API */
export interface INetworkAPI {
  /** 发起请求 */
  request<T = any>(options: RequestOptions): Promise<RequestResult<T>>;
  /** 下载文件 */
  downloadFile(options: DownloadOptions): Promise<DownloadResult>;
  /** 上传文件 */
  uploadFile(options: UploadOptions): Promise<UploadResult>;
}

export interface RequestOptions {
  url: string;
  method?: 'GET' | 'POST' | 'PUT' | 'DELETE' | 'OPTIONS' | 'HEAD' | 'PATCH';
  header?: Record<string, string>;
  data?: any;
  timeout?: number;
  dataType?: 'json' | 'text' | 'base64';
}

export interface RequestResult<T = any> {
  statusCode: number;
  data: T;
  header: Record<string, string>;
}

export interface DownloadOptions {
  url: string;
  header?: Record<string, string>;
  filePath?: string;
  timeout?: number;
}

export interface DownloadResult {
  tempFilePath: string;
  statusCode: number;
}

export interface UploadOptions {
  url: string;
  filePath: string;
  name: string;
  header?: Record<string, string>;
  formData?: Record<string, string>;
  timeout?: number;
}

export interface UploadResult {
  data: any;
  statusCode: number;
}

/** 日志级别 */
export enum LogLevel {
  DEBUG = 'debug',
  INFO = 'info',
  WARN = 'warn',
  ERROR = 'error',
}

/** 日志配置 */
export interface LogConfig {
  level: LogLevel;
  enable?: boolean;
  tag?: string;
  maxCacheSize?: number;
  uploadUrl?: string;
}
