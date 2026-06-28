/**
 * API related type definitions
 */

export interface ApiResponse<T = any> {
  success: boolean;
  data?: T;
  error?: ApiError;
  message?: string;
}

export interface ApiError {
  code: string;
  message: string;
  details?: Record<string, any>;
}

export interface PaginationQuery {
  page?: number;
  pageSize?: number;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}

export interface PaginationResponse<T> {
  data: T[];
  total: number;
  page: number;
  pageSize: number;
  hasMore: boolean;
}

export interface ApiRequestConfig {
  method: 'GET' | 'POST' | 'PUT' | 'DELETE' | 'PATCH';
  url: string;
  headers?: Record<string, string>;
  body?: any;
  timeout?: number;
  withAuth?: boolean;
}

export type ApiEndpoint = 
  | '/api/auth/login'
  | '/api/auth/register'
  | '/api/auth/refresh'
  | '/api/applets'
  | '/api/applets/:id'
  | '/api/applets/:id/versions'
  | '/api/applets/:id/package'
  | '/api/analytics/events'
  | '/api/analytics/errors';

export interface ApiRouteConfig {
  endpoint: ApiEndpoint;
  method: string;
  description: string;
  authRequired: boolean;
  permissions?: string[];
}