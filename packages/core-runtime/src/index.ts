/**
 * MicroApp Container SDK - Core Runtime
 * 
 * This package provides the core runtime components for running
 * mini-programs across different platforms including JavaScript engine,
 * rendering engine, and bridge layers.
 */

// Core Runtime Engine
export * from './engine/js-engine';
export * from './engine/render-engine';
export * from './engine/virtual-dom';

// Bridge Layers
export * from './bridge/api-bridge';
export * from './bridge/component-bridge';
export * from './bridge/event-bridge';

// Core Managers
export * from './manager/applet-manager';
export * from './manager/package-manager';
export * from './manager/storage-manager';
export * from './manager/cache-manager';

// Utilities
export * from './utils/logger';
export * from './utils/performance';
export * from './utils/security';

// Core Runtime Class
export { MicroAppRuntime } from './runtime';