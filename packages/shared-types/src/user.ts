/**
 * User related type definitions
 */

export type UserRole = 'user' | 'developer' | 'admin';

export interface User {
  id: string;
  username: string;
  email: string;
  role: UserRole;
  avatar?: string;
  createdAt: Date;
  updatedAt: Date;
}

export interface UserCreateInfo {
  username: string;
  email: string;
  password: string;
  role?: UserRole;
}

export interface UserUpdateInfo {
  username?: string;
  email?: string;
  avatar?: string;
  role?: UserRole;
}

export interface LoginRequest {
  email: string;
  password: string;
}

export interface LoginResponse {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
  user: User;
}

export interface AuthTokenPayload {
  userId: string;
  email: string;
  role: UserRole;
  iat: number;
  exp: number;
}

export interface Permission {
  resource: string;
  action: 'read' | 'write' | 'delete' | 'admin';
}

export interface RolePermission {
  role: UserRole;
  permissions: Permission[];
}