import * as path from 'path';
import { copyDir, readFile, writeFile, ensureDir } from './file';
import { TemplateInfo } from '../types';

const TEMPLATES_DIR = path.resolve(__dirname, '../templates');

export async function getTemplates(): Promise<TemplateInfo[]> {
  const fs = require('fs-extra');
  const templateDirs = fs.readdirSync(TEMPLATES_DIR).filter((dir: string) => {
    const stat = fs.statSync(path.join(TEMPLATES_DIR, dir));
    return stat.isDirectory();
  });

  const templates: TemplateInfo[] = [];
  for (const dir of templateDirs) {
    const templatePath = path.join(TEMPLATES_DIR, dir);
    const packageJsonPath = path.join(templatePath, 'template.json');
    let description = '';

    if (fs.existsSync(packageJsonPath)) {
      const pkg = fs.readJSONSync(packageJsonPath);
      description = pkg.description || '';
    }

    templates.push({
      name: dir,
      description,
      path: templatePath,
    });
  }

  return templates;
}

export function getTemplatesSync(): TemplateInfo[] {
  const fs = require('fs-extra');
  const templateDirs = fs.readdirSync(TEMPLATES_DIR).filter((dir: string) => {
    const stat = fs.statSync(path.join(TEMPLATES_DIR, dir));
    return stat.isDirectory();
  });

  const templates: TemplateInfo[] = [];
  for (const dir of templateDirs) {
    const templatePath = path.join(TEMPLATES_DIR, dir);
    const packageJsonPath = path.join(templatePath, 'template.json');
    let description = '';

    if (fs.existsSync(packageJsonPath)) {
      const pkg = fs.readJSONSync(packageJsonPath);
      description = pkg.description || '';
    }

    templates.push({
      name: dir,
      description,
      path: templatePath,
    });
  }

  return templates;
}

export async function copyTemplate(templateName: string, destPath: string, data: Record<string, string> = {}): Promise<void> {
  const templatePath = path.join(TEMPLATES_DIR, templateName);
  const fs = require('fs-extra');

  if (!fs.existsSync(templatePath)) {
    throw new Error(`Template "${templateName}" not found`);
  }

  await ensureDir(destPath);
  await copyTemplateFiles(templatePath, destPath, data);
}

async function copyTemplateFiles(srcDir: string, destDir: string, data: Record<string, string>): Promise<void> {
  const fs = require('fs-extra');
  const entries = fs.readdirSync(srcDir);

  for (const entry of entries) {
    const srcPath = path.join(srcDir, entry);
    const destEntry = replaceTemplateVars(entry, data);
    const destPath = path.join(destDir, destEntry);

    const stat = fs.statSync(srcPath);

    if (stat.isDirectory()) {
      await ensureDir(destPath);
      await copyTemplateFiles(srcPath, destPath, data);
    } else if (stat.isFile()) {
      if (entry.endsWith('.template')) {
        const content = await readFile(srcPath);
        const rendered = replaceTemplateVars(content, data);
        const finalDestPath = destPath.replace(/\.template$/, '');
        await writeFile(finalDestPath, rendered);
      } else {
        await fs.copy(srcPath, destPath);
      }
    }
  }
}

function replaceTemplateVars(content: string, data: Record<string, string>): string {
  return content.replace(/\{\{(\w+)\}\}/g, (match, key) => {
    return data[key] !== undefined ? data[key] : match;
  });
}

export async function generateReadme(projectName: string, template: string): Promise<string> {
  return `# ${projectName}

基于 MicroApp 的小程序项目。

## 项目结构

\`\`\`
${projectName}/
├── app.js          # 小程序入口
├── app.json        # 全局配置
├── app.wxss        # 全局样式
└── pages/          # 页面目录
    └── index/      # 首页
        ├── index.js
        ├── index.wxml
        ├── index.wxss
        └── index.json
\`\`\`

## 使用

### 开发

\`\`\`bash
microapp dev
\`\`\`

### 构建

\`\`\`bash
microapp build
\`\`\`

### 预览

\`\`\`bash
microapp preview
\`\`\`

## 模板

当前使用模板: ${template}

## License

MIT
`;
}
