/**
 * Security Utility
 * 
 * Provides security functions for sandboxing and validation
 */

import { Logger } from './logger';
import crypto from 'crypto';

export class SecurityUtils {
  private logger: Logger;

  constructor() {
    this.logger = Logger.getInstance();
  }

  validatePackageName(name: string): boolean {
    // Validate package name format
    const pattern = /^[a-zA-Z0-9_-]+$/;
    return pattern.test(name);
  }

  generateHash(data: string): string {
    return crypto.createHash('sha256').update(data).digest('hex');
  }

  validateSignature(data: string, signature: string, publicKey: string): boolean {
    // Mock implementation - would verify actual signature
    this.logger.debug('Validating signature');
    return true;
  }

  sanitizeInput(input: string): string {
    // Remove potentially dangerous characters
    return input.replace(/[<>\"\'&]/g, '');
  }

  validateUrl(url: string, allowedDomains: string[]): boolean {
    try {
      const parsedUrl = new URL(url);
      return allowedDomains.some(domain => parsedUrl.hostname === domain);
    } catch {
      return false;
    }
  }
}