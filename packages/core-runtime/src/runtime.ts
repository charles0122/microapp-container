/**
 * MicroApp Core Runtime
 * 
 * Main runtime class that orchestrates all components
 */

import { SDKConfig, AppletInfo, LaunchOptions, SDKState } from '@microapp/shared-types';
import { JSEngine } from './engine/js-engine';
import { RenderEngine } from './engine/render-engine';
import { AppletManager } from './manager/applet-manager';
import { PackageManager } from './manager/package-manager';
import { Logger } from './utils/logger';

export class MicroAppRuntime {
  private jsEngine: JSEngine;
  private renderEngine: RenderEngine;
  private appletManager: AppletManager;
  private packageManager: PackageManager;
  private logger: Logger;
  private state: SDKState;

  constructor() {
    this.logger = Logger.getInstance();
    this.state = {
      initialized: false,
      installedApplets: [],
      cachedPackages: {}
    };
  }

  /**
   * Initialize the runtime with configuration
   */
  async init(config: SDKConfig): Promise<void> {
    this.logger.info('Initializing MicroApp Runtime', config);

    // Initialize JavaScript engine
    this.jsEngine = new JSEngine(config.platform);
    await this.jsEngine.init();

    // Initialize rendering engine
    this.renderEngine = new RenderEngine(config.platform);
    await this.renderEngine.init();

    // Initialize applet manager
    this.appletManager = new AppletManager(config);
    await this.appletManager.init();

    // Initialize package manager
    this.packageManager = new PackageManager(config);
    await this.packageManager.init();

    this.state.initialized = true;
    this.logger.info('MicroApp Runtime initialized successfully');
  }

  /**
   * Launch a mini-program
   */
  async launchApplet(options: LaunchOptions): Promise<void> {
    if (!this.state.initialized) {
      throw new Error('Runtime not initialized');
    }

    this.logger.info('Launching applet', options);

    // Get applet info
    const appletInfo = await this.appletManager.getAppletInfo(options.appletId);

    // Download and verify package
    const packageInfo = await this.packageManager.loadPackage(
      options.appletId,
      options.version
    );

    // Initialize JS context
    const jsContext = await this.jsEngine.createContext(appletInfo.id);

    // Create render context
    const renderContext = await this.renderEngine.createContext(appletInfo.id);

    // Load applet code
    await this.loadAppletCode(jsContext, packageInfo);

    // Start applet
    await this.appletManager.startApplet(appletInfo, jsContext, renderContext, options);

    this.state.currentApplet = appletInfo;
    this.logger.info('Applet launched successfully', { appletId: options.appletId });
  }

  /**
   * Close current mini-program
   */
  async closeApplet(): Promise<void> {
    if (!this.state.currentApplet) {
      return;
    }

    this.logger.info('Closing applet', { appletId: this.state.currentApplet.id });

    await this.appletManager.closeApplet(this.state.currentApplet.id);

    // Clean up JS context
    await this.jsEngine.destroyContext(this.state.currentApplet.id);

    // Clean up render context
    await this.renderEngine.destroyContext(this.state.currentApplet.id);

    this.state.currentApplet = undefined;
    this.logger.info('Applet closed successfully');
  }

  /**
   * Get installed applets
   */
  getInstalledApplets(): AppletInfo[] {
    return this.state.installedApplets;
  }

  /**
   * Get current applet
   */
  getCurrentApplet(): AppletInfo | undefined {
    return this.state.currentApplet;
  }

  /**
   * Preload an applet
   */
  async preloadApplet(appletId: string, version?: string): Promise<void> {
    this.logger.info('Preloading applet', { appletId, version });
    await this.packageManager.preloadPackage(appletId, version);
  }

  /**
   * Clear cache
   */
  async clearCache(): Promise<void> {
    this.logger.info('Clearing cache');
    await this.packageManager.clearCache();
    this.state.cachedPackages = {};
  }

  /**
   * Get runtime state
   */
  getState(): SDKState {
    return this.state;
  }

  /**
   * Load applet code into JS context
   */
  private async loadAppletCode(jsContext: any, packageInfo: any): Promise<void> {
    // Implementation details would go here
    // This would involve loading the JS code from the package
    // and executing it in the JS context
    this.logger.debug('Loading applet code', { packageInfo });
  }

  /**
   * Destroy runtime
   */
  async destroy(): Promise<void> {
    this.logger.info('Destroying runtime');

    if (this.state.currentApplet) {
      await this.closeApplet();
    }

    await this.jsEngine.destroy();
    await this.renderEngine.destroy();
    await this.appletManager.destroy();
    await this.packageManager.destroy();

    this.state.initialized = false;
    this.logger.info('Runtime destroyed successfully');
  }
}