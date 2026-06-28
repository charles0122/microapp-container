import * as vscode from 'vscode';
import { registerWxmlCompletion } from './completion/wxmlCompletion';
import { registerWxssCompletion } from './completion/wxssCompletion';
import { registerJsCompletion } from './completion/jsCompletion';
import { registerWxmlHover } from './hover/wxmlHover';
import { AppletTreeProvider } from './sidebar/appletTree';
import { logger } from './utils/logger';

export function activate(context: vscode.ExtensionContext) {
  logger.info('MicroApp 插件激活');

  registerWxmlCompletion(context);
  registerWxssCompletion(context);
  registerJsCompletion(context);

  registerWxmlHover(context);

  const treeProvider = new AppletTreeProvider();
  vscode.window.registerTreeDataProvider('microapp-sidebar', treeProvider);

  const refreshCommand = vscode.commands.registerCommand('microapp.refreshSidebar', () => {
    treeProvider.refresh();
  });
  context.subscriptions.push(refreshCommand);

  logger.info('MicroApp 插件激活完成');
}

export function deactivate() {
  logger.info('MicroApp 插件已卸载');
}
