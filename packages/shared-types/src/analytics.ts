/**
 * Analytics related type definitions
 */

export type AnalyticsEventType = 
  | 'applet_launch'
  | 'applet_close'
  | 'applet_error'
  | 'user_action'
  | 'api_call'
  | 'performance_metric'
  | 'page_view';

export interface AnalyticsEvent {
  eventType: AnalyticsEventType;
  appletId: string;
  userId?: string;
  sessionId?: string;
  timestamp: Date;
  properties: Record<string, any>;
}

export interface AnalyticsQuery {
  appletId?: string;
  userId?: string;
  eventType?: AnalyticsEventType;
  startDate?: Date;
  endDate?: Date;
  page?: number;
  pageSize?: number;
}

export interface AnalyticsAggregation {
  eventType: AnalyticsEventType;
  count: number;
  avgDuration?: number;
  avgMemoryUsage?: number;
  avgCpuUsage?: number;
}

export interface PerformanceMetric {
  metricType: string;
  value: number;
  unit: string;
  appletId: string;
  version: string;
  timestamp: Date;
  metadata?: Record<string, any>;
}

export interface ErrorLog {
  id: string;
  appletId: string;
  version: string;
  errorType: string;
  errorMessage: string;
  stackTrace: string;
  deviceInfo: Record<string, any>;
  userId?: string;
  createdAt: Date;
}

export interface UserBehaviorLog {
  userId: string;
  appletId: string;
  actionType: string;
  actionData: Record<string, any>;
  duration?: number;
  createdAt: Date;
}

export interface DashboardMetrics {
  totalApplets: number;
  activeUsers: number;
  totalDownloads: number;
  avgRating: number;
  errorRate: number;
  avgLaunchTime: number;
  dateRange: {
    start: Date;
    end: Date;
  };
}