/**
 * 小程序类型定义
 */

/** 小程序配置 */
export interface AppletConfig {
  id: string;
  name: string;
  version: string;
  icon?: string;
  description?: string;
  pages?: string[];
  window?: AppletWindow;
  tabBar?: AppletTabBar;
  preload?: boolean;
  debug?: boolean;
}

/** 小程序窗口配置 */
export interface AppletWindow {
  navigationBarTitleText?: string;
  navigationBarBackgroundColor?: string;
  navigationBarTextStyle?: 'white' | 'black';
  backgroundColor?: string;
  backgroundTextStyle?: 'dark' | 'light';
  enablePullDownRefresh?: boolean;
  onReachBottomDistance?: number;
}

/** 小程序 TabBar 配置 */
export interface AppletTabBar {
  list: AppletTabBarItem[];
  color?: string;
  selectedColor?: string;
  backgroundColor?: string;
  borderStyle?: 'black' | 'white';
}

/** 小程序 TabBar 项 */
export interface AppletTabBarItem {
  pagePath: string;
  text?: string;
  iconPath?: string;
  selectedIconPath?: string;
}

/** 小程序信息 */
export interface AppletInfo {
  id: string;
  name: string;
  version: string;
  status: AppletStatus;
  launchOptions?: LaunchOptions;
  createdAt?: number;
  updatedAt?: number;
}

/** 小程序状态 */
export enum AppletStatus {
  IDLE = 'idle',
  LOADING = 'loading',
  RUNNING = 'running',
  ERROR = 'error',
  CLOSED = 'closed',
}

/** 启动选项 */
export interface LaunchOptions {
  page?: string;
  query?: Record<string, string>;
  scene?: string;
  referrerInfo?: ReferrerInfo;
  extraData?: Record<string, any>;
}

/** 来源信息 */
export interface ReferrerInfo {
  appId?: string;
  sourceServiceId?: string;
  extraData?: Record<string, any>;
}

/** SDK 配置 */
export interface SDKConfig {
  appId: string;
  appSecret: string;
  serverUrl: string;
  debug?: boolean;
  env?: 'production' | 'development' | 'test';
  timeout?: number;
  cacheDir?: string;
}

/** 小程序包信息 */
export interface AppletPackage {
  id: string;
  version: string;
  url: string;
  size?: number;
  checksum?: string;
  pages: string[];
  dependencies?: Record<string, string>;
}

/** 小程序错误 */
export interface AppletError {
  code: string;
  message: string;
  details?: any;
}

/** 存储数据项 */
export interface StorageItem<T = any> {
  key: string;
  value: T;
  timestamp: number;
  expires?: number;
}

/** 小程序事件 */
export interface AppletEvent {
  type: string;
  data?: any;
  timestamp: number;
}

/** 小程序生命周期 */
export type AppletLifeCycle = 
  | 'onLaunch'
  | 'onShow'
  | 'onHide'
  | 'onError'
  | 'onPageNotFound'
  | 'onUnhandledRejection';

/** 容器props */
export interface ContainerProps {
  appletId: string;
  initialPage?: string;
  query?: Record<string, string>;
  onLoad?: (info: AppletInfo) => void;
  onError?: (error: AppletError) => void;
  onClose?: () => void;
  onNavigationBarChange?: (config: AppletWindow) => void;
  style?: any;
  className?: string;
}

/** 商店props */
export interface StoreProps {
  onAppletSelect?: (applet: AppletInfo) => void;
  categories?: string[];
  showSearch?: boolean;
  showCategories?: boolean;
  onSearch?: (keyword: string) => void;
}

/** 小程序商店项 */
export interface StoreAppletItem {
  id: string;
  name: string;
  icon?: string;
  description?: string;
  category?: string;
  version?: string;
  size?: number;
}
