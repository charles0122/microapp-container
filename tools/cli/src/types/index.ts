export interface WxmlNode {
  type: 'element' | 'text' | 'comment';
  tag?: string;
  attrs?: Record<string, string>;
  children?: WxmlNode[];
  content?: string;
}

export interface WxssRule {
  selector: string;
  declarations: WxssDeclaration[];
}

export interface WxssDeclaration {
  property: string;
  value: string;
}

export interface AppConfig {
  pages: string[];
  window?: {
    navigationBarTitleText?: string;
    navigationBarBackgroundColor?: string;
    navigationBarTextStyle?: string;
    backgroundColor?: string;
  };
  tabBar?: {
    color?: string;
    selectedColor?: string;
    backgroundColor?: string;
    borderStyle?: string;
    list: Array<{
      pagePath: string;
      text: string;
      iconPath?: string;
      selectedIconPath?: string;
    }>;
  };
  [key: string]: any;
}

export interface PageConfig {
  navigationBarTitleText?: string;
  navigationBarBackgroundColor?: string;
  navigationBarTextStyle?: string;
  backgroundColor?: string;
  enablePullDownRefresh?: boolean;
  [key: string]: any;
}

export interface CompiledPage {
  path: string;
  wxml: WxmlNode[];
  wxss: WxssRule[];
  js: string;
  json: PageConfig;
}

export interface CompiledApp {
  config: AppConfig;
  appJs: string;
  appWxss: WxssRule[];
  pages: CompiledPage[];
}

export interface CliConfig {
  projectName?: string;
  outputDir?: string;
  sourceDir?: string;
  devServer?: {
    port?: number;
    host?: string;
  };
  [key: string]: any;
}

export interface TemplateInfo {
  name: string;
  description: string;
  path: string;
}
