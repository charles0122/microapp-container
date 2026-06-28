/**
 * Event Bridge
 * 
 * Handles event communication between JavaScript and native layers
 */

import { Logger } from '../utils/logger';

export interface Event {
  type: string;
  data: any;
  timestamp: number;
}

export interface EventListener {
  id: string;
  event: string;
  callback: (data: any) => void;
}

export class EventBridge {
  private logger: Logger;
  private listeners: Map<string, EventListener[]> = new Map();
  private eventQueue: Event[] = [];

  constructor() {
    this.logger = Logger.getInstance();
  }

  /**
   * Register event listener
   */
  addEventListener(event: string, callback: (data: any) => void): string {
    this.logger.debug('Adding event listener:', event);

    const listenerId = this.generateListenerId();
    const listener: EventListener = {
      id: listenerId,
      event,
      callback,
    };

    if (!this.listeners.has(event)) {
      this.listeners.set(event, []);
    }

    this.listeners.get(event)!.push(listener);
    this.logger.debug('Event listener added:', { event, listenerId });

    return listenerId;
  }

  /**
   * Remove event listener
   */
  removeEventListener(listenerId: string): void {
    this.logger.debug('Removing event listener:', listenerId);

    for (const [event, listeners] of this.listeners) {
      const index = listeners.findIndex(l => l.id === listenerId);
      if (index !== -1) {
        listeners.splice(index, 1);
        this.logger.debug('Event listener removed:', { event, listenerId });
        return;
      }
    }
  }

  /**
   * Emit an event
   */
  emitEvent(type: string, data: any): void {
    this.logger.debug('Emitting event:', { type, data });

    const event: Event = {
      type,
      data,
      timestamp: Date.now(),
    };

    this.eventQueue.push(event);
    this.processEventQueue();
  }

  /**
   * Process event queue
   */
  private processEventQueue(): void {
    while (this.eventQueue.length > 0) {
      const event = this.eventQueue.shift();
      if (event) {
        this.dispatchEvent(event);
      }
    }
  }

  /**
   * Dispatch event to listeners
   */
  private dispatchEvent(event: Event): void {
    this.logger.debug('Dispatching event:', event.type);

    const listeners = this.listeners.get(event.type);
    if (!listeners || listeners.length === 0) {
      this.logger.debug('No listeners for event:', event.type);
      return;
    }

    for (const listener of listeners) {
      try {
        listener.callback(event.data);
        this.logger.debug('Event callback executed:', { 
          event: event.type, 
          listenerId: listener.id 
        });
      } catch (error) {
        this.logger.error('Event callback failed:', { 
          event: event.type, 
          listenerId: listener.id,
          error 
        });
      }
    }
  }

  /**
   * Get all registered events
   */
  getRegisteredEvents(): string[] {
    return Array.from(this.listeners.keys());
  }

  /**
   * Get listeners for an event
   */
  getEventListeners(event: string): EventListener[] {
    return this.listeners.get(event) || [];
  }

  /**
   * Clear all listeners
   */
  clearAllListeners(): void {
    this.logger.info('Clearing all event listeners');
    this.listeners.clear();
  }

  /**
   * Generate unique listener ID
   */
  private generateListenerId(): string {
    return `listener_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }

  /**
   * Emit lifecycle event
   */
  emitLifecycleEvent(lifecycle: string, appletId: string, data?: any): void {
    this.logger.debug('Emitting lifecycle event:', { lifecycle, appletId });
    this.emitEvent(`lifecycle:${lifecycle}`, { appletId, ...data });
  }

  /**
   * Emit error event
   */
  emitErrorEvent(appletId: string, error: Error): void {
    this.logger.error('Emitting error event:', { appletId, error });
    this.emitEvent('error', {
      appletId,
      error: {
        message: error.message,
        stack: error.stack,
      },
    });
  }

  /**
   * Emit performance event
   */
  emitPerformanceEvent(appletId: string, metrics: any): void {
    this.logger.debug('Emitting performance event:', { appletId, metrics });
    this.emitEvent('performance', { appletId, metrics });
  }
}