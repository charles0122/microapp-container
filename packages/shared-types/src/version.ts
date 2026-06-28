/**
 * Version related type definitions
 */

export type VersionStatus = 'draft' | 'pending' | 'approved' | 'rejected';

export interface Version {
  id: string;
  appletId: string;
  version: string;
  description: string;
  packageUrl: string;
  packageSize: number;
  packageHash: string;
  status: VersionStatus;
  createdAt: Date;
  publishedAt?: Date;
}

export interface VersionCreateInfo {
  appletId: string;
  version: string;
  description: string;
  packageFile?: File | Buffer;
}

export interface VersionUpdateInfo {
  description?: string;
  status?: VersionStatus;
}

export interface VersionListQuery {
  appletId: string;
  status?: VersionStatus;
  page?: number;
  pageSize?: number;
}

export interface VersionListResponse {
  data: Version[];
  total: number;
  page: number;
  pageSize: number;
}

export interface PackageInfo {
  url: string;
  size: number;
  hash: string;
  downloadedAt?: Date;
}

export interface PackageManifest {
  version: string;
  name: string;
  description: string;
  pages: string[];
  components: string[];
  dependencies: Record<string, string>;
  createdAt: Date;
}