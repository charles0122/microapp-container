/**
 * Virtual DOM Implementation
 * 
 * Provides efficient rendering through virtual DOM diff algorithm
 */

import { Logger } from '../utils/logger';

export interface VNode {
  type: string;
  key?: string;
  props: Record<string, any>;
  children?: VNode[];
  text?: string;
}

export interface VNodeDiff {
  type: 'create' | 'update' | 'delete' | 'move';
  vnode?: VNode;
  oldVnode?: VNode;
  index?: number;
}

export class VirtualDOM {
  private logger: Logger;

  constructor() {
    this.logger = Logger.getInstance();
  }

  /**
   * Create a virtual node
   */
  createVNode(
    type: string,
    props: Record<string, any> = {},
    children: VNode[] | string = []
  ): VNode {
    const vnode: VNode = {
      type,
      props,
      key: props.key,
    };

    if (typeof children === 'string') {
      vnode.text = children;
    } else if (Array.isArray(children)) {
      vnode.children = children.map(child => 
        typeof child === 'string' ? this.createTextVNode(child) : child
      );
    }

    return vnode;
  }

  /**
   * Create text virtual node
   */
  createTextVNode(text: string): VNode {
    return {
      type: 'text',
      text,
      props: {},
    };
  }

  /**
   * Diff two virtual nodes
   */
  diff(oldVnode: VNode | null, newVnode: VNode | null): VNodeDiff[] {
    const diffs: VNodeDiff[] = [];

    if (!oldVnode && newVnode) {
      diffs.push({ type: 'create', vnode: newVnode });
    } else if (oldVnode && !newVnode) {
      diffs.push({ type: 'delete', oldVnode });
    } else if (oldVnode && newVnode) {
      if (this.isSameVNode(oldVnode, newVnode)) {
        // Compare children
        const childDiffs = this.diffChildren(oldVnode.children || [], newVnode.children || []);
        diffs.push(...childDiffs);
        
        // Compare props
        const propDiffs = this.diffProps(oldVnode.props, newVnode.props);
        if (propDiffs.length > 0) {
          diffs.push({ type: 'update', oldVnode, vnode: newVnode });
        }
      } else {
        // Different nodes, replace
        diffs.push({ type: 'delete', oldVnode });
        diffs.push({ type: 'create', vnode: newVnode });
      }
    }

    return diffs;
  }

  /**
   * Diff children arrays
   */
  private diffChildren(oldChildren: VNode[], newChildren: VNode[]): VNodeDiff[] {
    const diffs: VNodeDiff[] = [];
    const oldKeys: Record<string, number> = {};
    const newKeys: Record<string, number> = {};

    // Build key maps
    oldChildren.forEach((child, index) => {
      if (child.key) oldKeys[child.key] = index;
    });
    newChildren.forEach((child, index) => {
      if (child.key) newKeys[child.key] = index;
    });

    // Handle children without keys
    const maxLen = Math.max(oldChildren.length, newChildren.length);
    for (let i = 0; i < maxLen; i++) {
      const oldChild = oldChildren[i];
      const newChild = newChildren[i];

      if (!oldChild && newChild) {
        diffs.push({ type: 'create', vnode: newChild, index: i });
      } else if (oldChild && !newChild) {
        diffs.push({ type: 'delete', oldVnode: oldChild, index: i });
      } else if (oldChild && newChild) {
        const childDiffs = this.diff(oldChild, newChild);
        diffs.push(...childDiffs.map(d => ({ ...d, index: i })));
      }
    }

    return diffs;
  }

  /**
   * Diff props
   */
  private diffProps(oldProps: Record<string, any>, newProps: Record<string, any>): string[] {
    const changes: string[] = [];
    const allKeys = new Set([...Object.keys(oldProps), ...Object.keys(newProps)]);

    for (const key of allKeys) {
      if (oldProps[key] !== newProps[key]) {
        changes.push(key);
      }
    }

    return changes;
  }

  /**
   * Check if two vnodes are the same
   */
  private isSameVNode(vnode1: VNode, vnode2: VNode): boolean {
    return vnode1.type === vnode2.type && vnode1.key === vnode2.key;
  }

  /**
   * Render virtual node to string (for debugging)
   */
  renderToString(vnode: VNode): string {
    if (vnode.type === 'text') {
      return vnode.text || '';
    }

    const propsStr = Object.entries(vnode.props)
      .map(([key, value]) => `${key}="${value}"`)
      .join(' ');

    const childrenStr = (vnode.children || [])
      .map(child => this.renderToString(child))
      .join('');

    return `<${vnode.type} ${propsStr}>${childrenStr}</${vnode.type}>`;
  }
}