/**
 * useMicroApp Hook - 小程序操作 Hook
 */

import { useState, useCallback, useEffect } from 'react';
import { AppletInfo, AppletStatus, LaunchOptions, AppletError } from '../types/applet';
import { MicroAppSDK } from '../MicroAppSDK';
import { logger } from '../utils/logger';

interface UseMicroAppResult {
  appletInfo: AppletInfo | null;
  loading: boolean;
  error: AppletError | null;
  status: AppletStatus;
  launchApplet: (options?: LaunchOptions) => Promise<AppletInfo | null>;
  closeApplet: () => Promise<void>;
  preloadApplet: () => Promise<void>;
  refreshApplet: () => Promise<void>;
}

export function useMicroApp(appletId: string, options?: LaunchOptions): UseMicroAppResult {
  const [appletInfo, setAppletInfo] = useState<AppletInfo | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<AppletError | null>(null);
  const [status, setStatus] = useState<AppletStatus>(AppletStatus.IDLE);

  useEffect(() => {
    if (!MicroAppSDK.isInitialized()) {
      logger.warn('MicroAppSDK is not initialized');
    }
  }, []);

  const launchApplet = useCallback(async (launchOptions?: LaunchOptions): Promise<AppletInfo | null> => {
    if (!appletId) {
      const err: AppletError = { code: 'INVALID_APPLET_ID', message: '小程序ID无效' };
      setError(err);
      setStatus(AppletStatus.ERROR);
      return null;
    }

    setLoading(true);
    setError(null);
    setStatus(AppletStatus.LOADING);

    try {
      const mergedOptions = { ...options, ...launchOptions };
      const info = await MicroAppSDK.launchApplet(appletId, mergedOptions);
      setAppletInfo(info);
      setStatus(AppletStatus.RUNNING);
      logger.info('useMicroApp: applet launched', appletId);
      return info;
    } catch (err: any) {
      const errorObj: AppletError = {
        code: err.code || 'LAUNCH_ERROR',
        message: err.message || '启动小程序失败',
        details: err,
      };
      setError(errorObj);
      setStatus(AppletStatus.ERROR);
      logger.error('useMicroApp: launch error', err);
      return null;
    } finally {
      setLoading(false);
    }
  }, [appletId, options]);

  const closeApplet = useCallback(async (): Promise<void> => {
    setLoading(true);
    try {
      await MicroAppSDK.closeApplet();
      setAppletInfo(null);
      setStatus(AppletStatus.CLOSED);
      logger.info('useMicroApp: applet closed', appletId);
    } catch (err: any) {
      logger.error('useMicroApp: close error', err);
    } finally {
      setLoading(false);
    }
  }, [appletId]);

  const preloadApplet = useCallback(async (): Promise<void> => {
    if (!appletId) return;

    try {
      await MicroAppSDK.preloadApplet(appletId);
      logger.info('useMicroApp: applet preloaded', appletId);
    } catch (err: any) {
      logger.warn('useMicroApp: preload error', err);
    }
  }, [appletId]);

  const refreshApplet = useCallback(async (): Promise<void> => {
    if (appletInfo) {
      await closeApplet();
      await launchApplet();
    }
  }, [appletInfo, closeApplet, launchApplet]);

  return {
    appletInfo,
    loading,
    error,
    status,
    launchApplet,
    closeApplet,
    preloadApplet,
    refreshApplet,
  };
}

export default useMicroApp;
