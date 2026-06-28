import * as vscode from 'vscode';
import * as fs from 'fs';
import * as path from 'path';
import { logger } from '../utils/logger';

interface AppJson {
  pages?: string[];
  subPackages?: { root: string; pages: string[] }[];
  window?: any;
  tabBar?: any;
}

class AppletTreeItem extends vscode.TreeItem {
  children: AppletTreeItem[] = [];
  filePath?: string;

  constructor(
    label: string,
    collapsibleState: vscode.TreeItemCollapsibleState,
    filePath?: string
  ) {
    super(label, collapsibleState);
    this.filePath = filePath;

    if (filePath) {
      this.command = {
        command: 'vscode.open',
        title: '打开文件',
        arguments: [vscode.Uri.file(filePath)]
      };
    }
  }
}

export class AppletTreeProvider implements vscode.TreeDataProvider<AppletTreeItem> {
  private _onDidChangeTreeData: vscode.EventEmitter<AppletTreeItem | undefined | null | void> = new vscode.EventEmitter<AppletTreeItem | undefined | null | void>();
  readonly onDidChangeTreeData: vscode.Event<AppletTreeItem | undefined | null | void> = this._onDidChangeTreeData.event;

  private workspaceRoot: string | undefined;

  constructor() {
    const folders = vscode.workspace.workspaceFolders;
    this.workspaceRoot = folders ? folders[0].uri.fsPath : undefined;

    if (this.workspaceRoot) {
      const watcher = vscode.workspace.createFileSystemWatcher(
        new vscode.RelativePattern(this.workspaceRoot, 'app.json')
      );
      watcher.onDidChange(() => this.refresh());
      watcher.onDidCreate(() => this.refresh());
      watcher.onDidDelete(() => this.refresh());
    }
  }

  refresh(): void {
    logger.info('刷新侧边栏');
    this._onDidChangeTreeData.fire();
  }

  getTreeItem(element: AppletTreeItem): vscode.TreeItem {
    return element;
  }

  getChildren(element?: AppletTreeItem): Thenable<AppletTreeItem[]> {
    if (!this.workspaceRoot) {
      return Promise.resolve([
        new AppletTreeItem('未打开工作区', vscode.TreeItemCollapsibleState.None)
      ]);
    }

    if (!element) {
      return this.getRootItems();
    }

    return Promise.resolve(element.children);
  }

  private getRootItems(): Thenable<AppletTreeItem[]> {
    const items: AppletTreeItem[] = [];

    const appJsonPath = path.join(this.workspaceRoot!, 'app.json');
    if (!fs.existsSync(appJsonPath)) {
      items.push(new AppletTreeItem('未找到 app.json', vscode.TreeItemCollapsibleState.None));
      return Promise.resolve(items);
    }

    try {
      const appJsonContent = fs.readFileSync(appJsonPath, 'utf-8');
      const appJson: AppJson = JSON.parse(appJsonContent);

      const pagesItem = new AppletTreeItem('页面', vscode.TreeItemCollapsibleState.Expanded);
      pagesItem.iconPath = new vscode.ThemeIcon('file-directory');
      pagesItem.children = this.getPageItems(appJson);

      items.push(pagesItem);

      if (appJson.subPackages && appJson.subPackages.length > 0) {
        const subPackagesItem = new AppletTreeItem('分包', vscode.TreeItemCollapsibleState.Collapsed);
        subPackagesItem.iconPath = new vscode.ThemeIcon('file-submodule');
        subPackagesItem.children = this.getSubPackageItems(appJson.subPackages);
        items.push(subPackagesItem);
      }

      if (appJson.tabBar && appJson.tabBar.list && appJson.tabBar.list.length > 0) {
        const tabBarItem = new AppletTreeItem('TabBar', vscode.TreeItemCollapsibleState.Collapsed);
        tabBarItem.iconPath = new vscode.ThemeIcon('layout-menubar');
        tabBarItem.children = this.getTabBarItems(appJson.tabBar.list);
        items.push(tabBarItem);
      }

      const appConfigItem = new AppletTreeItem('app.json', vscode.TreeItemCollapsibleState.None);
      appConfigItem.iconPath = new vscode.ThemeIcon('settings-json');
      appConfigItem.filePath = appJsonPath;
      appConfigItem.command = {
        command: 'vscode.open',
        title: '打开 app.json',
        arguments: [vscode.Uri.file(appJsonPath)]
      };
      items.push(appConfigItem);

    } catch (error) {
      logger.error('解析 app.json 失败', error);
      items.push(new AppletTreeItem('app.json 解析失败', vscode.TreeItemCollapsibleState.None));
    }

    return Promise.resolve(items);
  }

  private getPageItems(appJson: AppJson): AppletTreeItem[] {
    if (!appJson.pages || appJson.pages.length === 0) {
      return [new AppletTreeItem('无页面', vscode.TreeItemCollapsibleState.None)];
    }

    return appJson.pages.map((pagePath, index) => {
      const pageName = path.basename(pagePath);
      const item = new AppletTreeItem(pageName, vscode.TreeItemCollapsibleState.None);
      item.iconPath = new vscode.ThemeIcon('file-code');
      item.description = `页面 ${index + 1}`;

      const wxmlPath = path.join(this.workspaceRoot!, `${pagePath}.wxml`);
      if (fs.existsSync(wxmlPath)) {
        item.filePath = wxmlPath;
        item.command = {
          command: 'vscode.open',
          title: '打开页面',
          arguments: [vscode.Uri.file(wxmlPath)]
        };
      }

      return item;
    });
  }

  private getSubPackageItems(subPackages: { root: string; pages: string[] }[]): AppletTreeItem[] {
    return subPackages.map(pkg => {
      const item = new AppletTreeItem(pkg.root, vscode.TreeItemCollapsibleState.Collapsed);
      item.iconPath = new vscode.ThemeIcon('package');
      item.children = pkg.pages.map(pagePath => {
        const pageName = path.basename(pagePath);
        const pageItem = new AppletTreeItem(pageName, vscode.TreeItemCollapsibleState.None);
        pageItem.iconPath = new vscode.ThemeIcon('file-code');

        const wxmlPath = path.join(this.workspaceRoot!, pkg.root, `${pagePath}.wxml`);
        if (fs.existsSync(wxmlPath)) {
          pageItem.filePath = wxmlPath;
          pageItem.command = {
            command: 'vscode.open',
            title: '打开页面',
            arguments: [vscode.Uri.file(wxmlPath)]
          };
        }

        return pageItem;
      });
      return item;
    });
  }

  private getTabBarItems(tabList: any[]): AppletTreeItem[] {
    return tabList.map((tab, index) => {
      const item = new AppletTreeItem(tab.text || `Tab ${index + 1}`, vscode.TreeItemCollapsibleState.None);
      item.iconPath = new vscode.ThemeIcon('window');
      item.description = tab.pagePath || '';

      if (tab.pagePath) {
        const wxmlPath = path.join(this.workspaceRoot!, `${tab.pagePath}.wxml`);
        if (fs.existsSync(wxmlPath)) {
          item.filePath = wxmlPath;
          item.command = {
            command: 'vscode.open',
            title: '打开 Tab 页面',
            arguments: [vscode.Uri.file(wxmlPath)]
          };
        }
      }

      return item;
    });
  }
}
