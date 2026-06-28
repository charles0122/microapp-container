/**
 * Applet (小程序) related type definitions
 */

export type AppletStatus = 'draft' | 'pending' | 'approved' | 'rejected' | 'offline';

export interface Applet {
  id: string;
  name: string;
  description: string;
  icon: string;
  version: string;
  category: string;
  developer: string;
  rating: number;
  downloads: number;
  status: AppletStatus;
  createdAt: Date;
  updatedAt: Date;
}

export interface AppletCreateInfo {
  name: string;
  description: string;
  category: string;
  icon?: string;
  developerId: string;
}

export interface AppletUpdateInfo {
  name?: string;
  description?: string;
  category?: string;
  icon?: string;
  status?: AppletStatus;
}

export interface AppletSearchQuery {
  keyword?: string;
  category?: string;
  status?: AppletStatus;
  developerId?: string;
  page?: number;
  pageSize?: number;
  sortBy?: 'name' | 'downloads' | 'rating' | 'createdAt';
  sortOrder?: 'asc' | 'desc';
}

export interface AppletListResponse {
  data: Applet[];
  total: number;
  page: number;
  pageSize: number;
  hasMore: boolean;
}

export interface Category {
  id: string;
  name: string;
  icon: string;
  sortOrder: number;
  createdAt: Date;
}