/**
 * 网络 API
 */

import { INetworkAPI, RequestOptions, RequestResult, DownloadOptions, DownloadResult, UploadOptions, UploadResult } from '../types/api';
import { logger } from '../utils/logger';
import { bridge } from '../utils/bridge';

class NetworkAPI implements INetworkAPI {
  private defaultTimeout: number = 30000;

  async request<T = any>(options: RequestOptions): Promise<RequestResult<T>> {
    const {
      url,
      method = 'GET',
      header = {},
      data,
      timeout = this.defaultTimeout,
      dataType = 'json',
    } = options;

    logger.debug('Network.request:', method, url);

    try {
      if (bridge.isAvailable()) {
        const result = await bridge.call<RequestResult<T>>('request', {
          url,
          method,
          header,
          data,
          timeout,
          dataType,
        });
        return result;
      }

      const response = await this.nativeFetch<T>({
        url,
        method,
        headers: header,
        body: data,
        timeout,
      });

      return {
        statusCode: response.status,
        data: response.data,
        header: response.headers,
      };
    } catch (error: any) {
      logger.error('Network.request error:', error);
      throw this.normalizeError(error);
    }
  }

  async downloadFile(options: DownloadOptions): Promise<DownloadResult> {
    const {
      url,
      header = {},
      filePath,
      timeout = this.defaultTimeout,
    } = options;

    logger.debug('Network.downloadFile:', url);

    try {
      if (bridge.isAvailable()) {
        const result = await bridge.call<DownloadResult>('downloadFile', {
          url,
          header,
          filePath,
          timeout,
        });
        return result;
      }

      throw new Error('downloadFile requires native module');
    } catch (error: any) {
      logger.error('Network.downloadFile error:', error);
      throw this.normalizeError(error);
    }
  }

  async uploadFile(options: UploadOptions): Promise<UploadResult> {
    const {
      url,
      filePath,
      name,
      header = {},
      formData = {},
      timeout = this.defaultTimeout,
    } = options;

    logger.debug('Network.uploadFile:', url, filePath);

    try {
      if (bridge.isAvailable()) {
        const result = await bridge.call<UploadResult>('uploadFile', {
          url,
          filePath,
          name,
          header,
          formData,
          timeout,
        });
        return result;
      }

      throw new Error('uploadFile requires native module');
    } catch (error: any) {
      logger.error('Network.uploadFile error:', error);
      throw this.normalizeError(error);
    }
  }

  private async nativeFetch<T>(options: {
    url: string;
    method: string;
    headers: Record<string, string>;
    body?: any;
    timeout: number;
  }): Promise<{ status: number; data: T; headers: Record<string, string> }> {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), options.timeout);

    try {
      const fetchOptions: RequestInit = {
        method: options.method,
        headers: options.headers,
        signal: controller.signal,
      };

      if (options.body && !['GET', 'HEAD'].includes(options.method)) {
        fetchOptions.body = typeof options.body === 'string' 
          ? options.body 
          : JSON.stringify(options.body);
      }

      const response = await fetch(options.url, fetchOptions);
      clearTimeout(timeoutId);

      const data = await response.json();
      
      const headers: Record<string, string> = {};
      response.headers.forEach((value, key) => {
        headers[key] = value;
      });

      return {
        status: response.status,
        data,
        headers,
      };
    } catch (error: any) {
      clearTimeout(timeoutId);
      throw error;
    }
  }

  private normalizeError(error: any): Error {
    if (error instanceof Error) {
      return error;
    }
    return new Error(typeof error === 'string' ? error : JSON.stringify(error));
  }
}

export const networkAPI = new NetworkAPI();

export default networkAPI;
