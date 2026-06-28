/**
 * UI API
 */

import { 
  IUIAction, 
  ModalOptions, 
  ModalResult, 
  ActionSheetOptions, 
  ActionSheetResult 
} from '../types/api';
import { logger } from '../utils/logger';
import { bridge } from '../utils/bridge';

class UIAction implements IUIAction {
  private loadingTimer?: NodeJS.Timeout;
  private defaultLoadingDuration = 30000;

  showLoading(title: string = '加载中...', mask: boolean = true): void {
    try {
      if (bridge.isAvailable()) {
        bridge.call('showLoading', title, mask);
      } else {
        logger.debug('showLoading (mock):', title);
      }
      
      if (this.loadingTimer) {
        clearTimeout(this.loadingTimer);
      }
      
      this.loadingTimer = setTimeout(() => {
        this.hideLoading();
        logger.warn('Loading timeout, auto hide after', this.defaultLoadingDuration, 'ms');
      }, this.defaultLoadingDuration);
    } catch (error) {
      logger.error('showLoading error:', error);
    }
  }

  hideLoading(): void {
    try {
      if (this.loadingTimer) {
        clearTimeout(this.loadingTimer);
        this.loadingTimer = undefined;
      }
      
      if (bridge.isAvailable()) {
        bridge.call('hideLoading');
      } else {
        logger.debug('hideLoading (mock)');
      }
    } catch (error) {
      logger.error('hideLoading error:', error);
    }
  }

  showToast(
    title: string, 
    icon: 'success' | 'error' | 'loading' | 'none' = 'none', 
    duration: number = 2000
  ): void {
    try {
      if (bridge.isAvailable()) {
        bridge.call('showToast', title, icon, duration);
      } else {
        logger.debug('showToast (mock):', title, icon, duration);
      }
    } catch (error) {
      logger.error('showToast error:', error);
    }
  }

  async showModal(options: ModalOptions): Promise<ModalResult> {
    try {
      const defaultOptions: ModalOptions = {
        title: '',
        content: '',
        confirmText: '确定',
        cancelText: '取消',
        showCancel: true,
        ...options,
      };

      if (bridge.isAvailable()) {
        const result = await bridge.call<{ confirm: boolean; cancel: boolean }>('showModal', defaultOptions);
        return result;
      } else {
        logger.debug('showModal (mock):', defaultOptions);
        return { confirm: true, cancel: false };
      }
    } catch (error) {
      logger.error('showModal error:', error);
      return { confirm: false, cancel: true };
    }
  }

  async showActionSheet(options: ActionSheetOptions): Promise<ActionSheetResult> {
    try {
      const defaultOptions: ActionSheetOptions = {
        itemList: [],
        itemColor: '#000000',
        alertText: '',
        ...options,
      };

      if (bridge.isAvailable()) {
        const result = await bridge.call<ActionSheetResult>('showActionSheet', defaultOptions);
        return result;
      } else {
        logger.debug('showActionSheet (mock):', defaultOptions);
        return { tapIndex: 0, errMsg: 'ok' };
      }
    } catch (error) {
      logger.error('showActionSheet error:', error);
      return { tapIndex: -1, errMsg: 'fail' };
    }
  }
}

export const uiAction = new UIAction();

export default uiAction;
