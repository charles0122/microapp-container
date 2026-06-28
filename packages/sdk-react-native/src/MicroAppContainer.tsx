/**
 * MicroAppContainer - 小程序容器组件
 */

import React, { useState, useEffect, useCallback } from 'react';
import {
  View,
  Text,
  StyleSheet,
  ActivityIndicator,
  TouchableOpacity,
  SafeAreaView,
  StatusBar,
  Platform,
} from 'react-native';
import { 
  ContainerProps, 
  AppletInfo, 
  AppletStatus,
  AppletError,
  AppletWindow,
} from './types/applet';
import { MicroAppSDK } from './MicroAppSDK';
import { useMicroApp } from './hooks/useMicroApp';
import { logger } from './utils/logger';

const defaultNavigationBarConfig: AppletWindow = {
  navigationBarTitleText: '小程序',
  navigationBarBackgroundColor: '#ffffff',
  navigationBarTextStyle: 'black',
  backgroundColor: '#f5f5f5',
};

export const MicroAppContainer: React.FC<ContainerProps> = ({
  appletId,
  initialPage,
  query,
  onLoad,
  onError,
  onClose,
  onNavigationBarChange,
  style,
}) => {
  const [navigationBarConfig, setNavigationBarConfig] = useState<AppletWindow>(defaultNavigationBarConfig);
  const [isReady, setIsReady] = useState(false);
  const [containerError, setContainerError] = useState<AppletError | null>(null);

  const { 
    appletInfo, 
    loading, 
    error, 
    status, 
    launchApplet, 
    closeApplet,
  } = useMicroApp(appletId, { page: initialPage, query });

  useEffect(() => {
    if (appletId) {
      handleLaunch();
    }
  }, [appletId]);

  useEffect(() => {
    if (appletInfo && status === AppletStatus.RUNNING) {
      setIsReady(true);
      onLoad?.(appletInfo);
      logger.info('MicroAppContainer: loaded', appletId);
    }
  }, [appletInfo, status]);

  useEffect(() => {
    if (error) {
      setContainerError(error);
      onError?.(error);
      logger.error('MicroAppContainer: error', error);
    }
  }, [error]);

  const handleLaunch = async () => {
    setContainerError(null);
    try {
      await launchApplet({ page: initialPage, query });
    } catch (err) {
      logger.error('MicroAppContainer: launch failed', err);
    }
  };

  const handleClose = useCallback(async () => {
    try {
      await closeApplet();
      onClose?.();
    } catch (err) {
      logger.error('MicroAppContainer: close failed', err);
    }
  }, [closeApplet, onClose]);

  const handleNavigationBarChange = useCallback((config: AppletWindow) => {
    setNavigationBarConfig(prev => ({ ...prev, ...config }));
    onNavigationBarChange?.(config);
  }, [onNavigationBarChange]);

  const renderLoading = () => (
    <View style={styles.centerContainer}>
      <ActivityIndicator size="large" color="#1890ff" />
      <Text style={styles.loadingText}>加载中...</Text>
    </View>
  );

  const renderError = (error: AppletError) => (
    <View style={styles.centerContainer}>
      <Text style={styles.errorIcon}>⚠️</Text>
      <Text style={styles.errorTitle}>加载失败</Text>
      <Text style={styles.errorMessage}>{error.message}</Text>
      <TouchableOpacity style={styles.retryButton} onPress={handleLaunch}>
        <Text style={styles.retryButtonText}>重试</Text>
      </TouchableOpacity>
    </View>
  );

  const renderContent = () => (
    <View style={styles.contentContainer}>
      <Text style={styles.appletName}>{appletInfo?.name || '小程序'}</Text>
      <Text style={styles.appletStatus}>
        状态: {status} | 版本: {appletInfo?.version || '1.0.0'}
      </Text>
      {query && Object.keys(query).length > 0 && (
        <View style={styles.queryContainer}>
          <Text style={styles.queryTitle}>页面参数:</Text>
          {Object.entries(query).map(([key, value]) => (
            <Text key={key} style={styles.queryItem}>{key}: {value}</Text>
          ))}
        </View>
      )}
    </View>
  );

  const renderNavigationBar = () => (
    <SafeAreaView style={[styles.navigationBar, { backgroundColor: navigationBarConfig.navigationBarBackgroundColor }]}>
      <StatusBar 
        barStyle={navigationBarConfig.navigationBarTextStyle === 'white' ? 'light-content' : 'dark-content'}
        backgroundColor={navigationBarConfig.navigationBarBackgroundColor}
      />
      <View style={styles.navigationBarContent}>
        <TouchableOpacity style={styles.backButton} onPress={handleClose}>
          <Text style={[
            styles.backButtonText,
            { color: navigationBarConfig.navigationBarTextStyle === 'white' ? '#fff' : '#333' }
          ]}>
            {Platform.OS === 'ios' ? '<' : '返回'}
          </Text>
        </TouchableOpacity>
        <Text style={[
          styles.navigationBarTitle,
          { color: navigationBarConfig.navigationBarTextStyle === 'white' ? '#fff' : '#333' }
        ]}>
          {navigationBarConfig.navigationBarTitleText}
        </Text>
        <View style={styles.navigationBarRight} />
      </View>
    </SafeAreaView>
  );

  if (!appletId) {
    return (
      <View style={styles.centerContainer}>
        <Text style={styles.errorTitle}>未指定小程序</Text>
        <Text style={styles.errorMessage}>请提供有效的 appletId</Text>
      </View>
    );
  }

  return (
    <View style={[styles.container, style]}>
      {renderNavigationBar()}
      
      <View style={[styles.content, { backgroundColor: navigationBarConfig.backgroundColor }]}>
        {loading && renderLoading()}
        
        {!loading && containerError && renderError(containerError)}
        
        {!loading && !containerError && isReady && renderContent()}
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#fff',
  },
  navigationBar: {
    height: Platform.OS === 'ios' ? 44 : 48,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: '#e5e5e5',
  },
  navigationBarContent: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
  },
  backButton: {
    width: 40,
    height: '100%',
    justifyContent: 'center',
  },
  backButtonText: {
    fontSize: 18,
    fontWeight: '500',
  },
  navigationBarTitle: {
    flex: 1,
    fontSize: 17,
    fontWeight: '600',
    textAlign: 'center',
  },
  navigationBarRight: {
    width: 40,
  },
  content: {
    flex: 1,
  },
  centerContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    padding: 20,
  },
  loadingText: {
    marginTop: 12,
    fontSize: 14,
    color: '#666',
  },
  errorIcon: {
    fontSize: 48,
    marginBottom: 16,
  },
  errorTitle: {
    fontSize: 18,
    fontWeight: '600',
    color: '#333',
    marginBottom: 8,
  },
  errorMessage: {
    fontSize: 14,
    color: '#666',
    textAlign: 'center',
    marginBottom: 20,
  },
  retryButton: {
    paddingHorizontal: 24,
    paddingVertical: 10,
    backgroundColor: '#1890ff',
    borderRadius: 4,
  },
  retryButtonText: {
    color: '#fff',
    fontSize: 14,
    fontWeight: '500',
  },
  contentContainer: {
    flex: 1,
    padding: 16,
  },
  appletName: {
    fontSize: 20,
    fontWeight: '600',
    color: '#333',
    marginBottom: 8,
  },
  appletStatus: {
    fontSize: 14,
    color: '#666',
    marginBottom: 16,
  },
  queryContainer: {
    backgroundColor: '#f5f5f5',
    padding: 12,
    borderRadius: 8,
  },
  queryTitle: {
    fontSize: 14,
    fontWeight: '600',
    color: '#333',
    marginBottom: 8,
  },
  queryItem: {
    fontSize: 13,
    color: '#666',
    marginVertical: 2,
  },
});

export default MicroAppContainer;
