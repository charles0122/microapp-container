/**
 * Component Bridge
 * 
 * Maps mini-program components to platform-specific implementations
 */

import { Logger } from '../utils/logger';

export interface ComponentDefinition {
  name: string;
  attributes: Record<string, string>;
  events: string[];
  platformImpl: string;
}

export class ComponentBridge {
  private logger: Logger;
  private componentRegistry: Map<string, ComponentDefinition> = new Map();

  constructor() {
    this.logger = Logger.getInstance();
    this.initializeStandardComponents();
  }

  /**
   * Register a component
   */
  registerComponent(definition: ComponentDefinition): void {
    this.logger.debug('Registering component:', definition.name);
    this.componentRegistry.set(definition.name, definition);
  }

  /**
   * Get component definition
   */
  getComponent(name: string): ComponentDefinition | undefined {
    return this.componentRegistry.get(name);
  }

  /**
   * Get all registered components
   */
  getAllComponents(): string[] {
    return Array.from(this.componentRegistry.keys());
  }

  /**
   * Convert component props for platform
   */
  convertProps(componentName: string, props: Record<string, any>): Record<string, any> {
    this.logger.debug('Converting props for component:', { componentName, props });

    const definition = this.componentRegistry.get(componentName);
    if (!definition) {
      return props;
    }

    const convertedProps: Record<string, any> = {};
    
    for (const [key, value] of Object.entries(props)) {
      // Handle attribute name conversion
      const attributeName = definition.attributes[key] || key;
      convertedProps[attributeName] = this.convertPropValue(key, value);
    }

    return convertedProps;
  }

  /**
   * Convert prop value based on type
   */
  private convertPropValue(key: string, value: any): any {
    // Handle special conversions
    switch (key) {
      case 'style':
        return this.convertStyle(value);
      case 'class':
        return this.convertClassName(value);
      default:
        return value;
    }
  }

  /**
   * Convert WXSS style to platform style
   */
  private convertStyle(style: any): any {
    if (typeof style === 'string') {
      // Parse WXSS string to style object
      return this.parseStyleString(style);
    }
    return style;
  }

  /**
   * Parse style string to object
   */
  private parseStyleString(styleStr: string): Record<string, string> {
    const style: Record<string, string> = {};
    const parts = styleStr.split(';');
    
    for (const part of parts) {
      const [key, value] = part.split(':').map(s => s.trim());
      if (key && value) {
        style[key] = value;
      }
    }
    
    return style;
  }

  /**
   * Convert class name
   */
  private convertClassName(className: any): string {
    if (Array.isArray(className)) {
      return className.join(' ');
    }
    return className;
  }

  /**
   * Initialize standard mini-program components
   */
  private initializeStandardComponents(): void {
    this.logger.info('Initializing standard components');

    // View component
    this.registerComponent({
      name: 'view',
      attributes: {
        'class': 'className',
        'style': 'style',
        'hidden': 'hidden',
      },
      events: ['tap', 'touchstart', 'touchmove', 'touchend', 'longtap'],
      platformImpl: 'div', // Would be platform-specific
    });

    // Text component
    this.registerComponent({
      name: 'text',
      attributes: {
        'class': 'className',
        'style': 'style',
        'selectable': 'selectable',
      },
      events: ['tap'],
      platformImpl: 'span',
    });

    // Image component
    this.registerComponent({
      name: 'image',
      attributes: {
        'src': 'src',
        'mode': 'mode',
        'class': 'className',
        'style': 'style',
        'lazy-load': 'lazyLoad',
      },
      events: ['tap', 'error', 'load'],
      platformImpl: 'img',
    });

    // Button component
    this.registerComponent({
      name: 'button',
      attributes: {
        'size': 'size',
        'type': 'type',
        'plain': 'plain',
        'disabled': 'disabled',
        'loading': 'loading',
        'class': 'className',
        'style': 'style',
      },
      events: ['tap'],
      platformImpl: 'button',
    });

    // Input component
    this.registerComponent({
      name: 'input',
      attributes: {
        'value': 'value',
        'type': 'type',
        'password': 'password',
        'placeholder': 'placeholder',
        'disabled': 'disabled',
        'maxlength': 'maxLength',
        'class': 'className',
        'style': 'style',
      },
      events: ['tap', 'focus', 'blur', 'input', 'confirm'],
      platformImpl: 'input',
    });

    // ScrollView component
    this.registerComponent({
      name: 'scroll-view',
      attributes: {
        'scroll-x': 'scrollX',
        'scroll-y': 'scrollY',
        'scroll-top': 'scrollTop',
        'scroll-left': 'scrollLeft',
        'class': 'className',
        'style': 'style',
      },
      events: ['scrolltoupper', 'scrolltolower', 'scroll'],
      platformImpl: 'div',
    });

    // List component
    this.registerComponent({
      name: 'list',
      attributes: {
        'class': 'className',
        'style': 'style',
      },
      events: ['tap'],
      platformImpl: 'ul',
    });

    this.logger.info('Standard components initialized successfully');
  }
}