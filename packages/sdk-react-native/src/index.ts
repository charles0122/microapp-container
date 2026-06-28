/**
 * MicroApp React Native SDK
 * 
 * 小程序容器 SDK 入口文件
 */

// SDK 主类
export { MicroAppSDK, default } from './MicroAppSDK';

// 组件
export { MicroAppContainer, default as MicroAppContainerDefault } from './MicroAppContainer';
export { AppletStore, default as AppletStoreDefault } from './AppletStore';

// Hooks
export { useMicroApp, default as useMicroAppDefault } from './hooks/useMicroApp';
export { useStorage, default as useStorageDefault } from './hooks/useStorage';

// API
export { storageAPI, default as StorageAPI } from './api/storage';
export { uiAction, default as UIAction } from './api/ui';
export { navigationAPI, default as NavigationAPI } from './api/navigation';
export { systemAPI, default as SystemAPI } from './api/system';
export { networkAPI, default as NetworkAPI } from './api/network';

// 工具
export { logger, default as Logger } from './utils/logger';
export { bridge, default as Bridge } from './utils/bridge';

// 类型
export * from './types/applet';
export * from './types/api';
