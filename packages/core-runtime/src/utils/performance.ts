/**
 * Performance Utility
 * 
 * Tracks and measures performance metrics
 */

import { Logger } from './logger';

export class PerformanceTracker {
  private logger: Logger;
  private metrics: Map<string, number[]> = new Map();

  constructor() {
    this.logger = Logger.getInstance();
  }

  startMeasure(name: string): number {
    return Date.now();
  }

  endMeasure(name: string, startTime: number): number {
    const duration = Date.now() - startTime;
    this.logger.debug(`Performance metric: ${name} took ${duration}ms`);
    
    if (!this.metrics.has(name)) {
      this.metrics.set(name, []);
    }
    this.metrics.get(name)!.push(duration);
    
    return duration;
  }

  getMetrics(name: string): { avg: number; min: number; max: number; count: number } | null {
    const values = this.metrics.get(name);
    if (!values || values.length === 0) return null;

    const avg = values.reduce((a, b) => a + b, 0) / values.length;
    const min = Math.min(...values);
    const max = Math.max(...values);

    return { avg, min, max, count: values.length };
  }

  clearMetrics(): void {
    this.metrics.clear();
  }
}