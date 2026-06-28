import * as vscode from 'vscode';
import { getTagByName, wxmlTags, commonAttributes } from '../data/wxmlData';
import { logger } from '../utils/logger';

export function registerWxmlHover(context: vscode.ExtensionContext) {
  logger.info('注册 WXML 悬浮提示');

  const hoverProvider = vscode.languages.registerHoverProvider('wxml', {
    provideHover(document: vscode.TextDocument, position: vscode.Position, token: vscode.CancellationToken) {
      const range = document.getWordRangeAtPosition(position, /[a-zA-Z-][a-zA-Z0-9-]*/);
      if (!range) {
        return undefined;
      }

      const word = document.getText(range);
      const lineText = document.lineAt(position).text;
      const textBeforeCursor = lineText.substring(0, range.start.character);

      if (isTagName(word, textBeforeCursor)) {
        const tag = getTagByName(word);
        if (tag) {
          return new vscode.Hover(buildTagHoverContent(tag), range);
        }
      }

      if (isAttributeName(word, textBeforeCursor)) {
        const tagName = getCurrentTagName(textBeforeCursor);
        const attr = findAttribute(word, tagName);
        if (attr) {
          return new vscode.Hover(buildAttributeHoverContent(attr), range);
        }
      }

      return undefined;
    }
  });

  context.subscriptions.push(hoverProvider);
}

function isTagName(word: string, textBefore: string): boolean {
  const tagMatch = textBefore.match(/<([a-zA-Z][a-zA-Z0-9-]*)$/);
  if (tagMatch && tagMatch[1] === word) {
    return true;
  }

  const tagInContent = textBefore.match(/<([a-zA-Z][a-zA-Z0-9-]*)\s[^<]*$/);
  if (tagInContent) {
    return false;
  }

  return false;
}

function isAttributeName(word: string, textBefore: string): boolean {
  const tagMatch = textBefore.match(/<([a-zA-Z][a-zA-Z0-9-]*)\s[^<]*$/);
  if (!tagMatch) {
    return false;
  }

  const attrMatch = textBefore.match(/([a-zA-Z][a-zA-Z0-9-]*)\s*$/);
  if (attrMatch && attrMatch[1] === word) {
    return true;
  }

  return false;
}

function getCurrentTagName(text: string): string | null {
  const match = text.match(/<([a-zA-Z][a-zA-Z0-9-]*)\s/);
  return match ? match[1] : null;
}

function findAttribute(attrName: string, tagName: string | null) {
  if (tagName) {
    const tag = getTagByName(tagName);
    if (tag) {
      const attr = tag.attributes.find(a => a.name === attrName);
      if (attr) {
        return attr;
      }
    }
  }

  return commonAttributes.find(a => a.name === attrName);
}

function buildTagHoverContent(tag: { name: string; description: string; attributes: { name: string; description: string; type?: string; defaultValue?: string; values?: string[] }[] }): vscode.MarkdownString {
  const md = new vscode.MarkdownString();
  md.appendMarkdown(`**<${tag.name}>**\n\n`);
  md.appendMarkdown(`${tag.description}\n\n`);
  md.appendMarkdown(`**常用属性**:\n`);

  const commonAttrs = tag.attributes.slice(0, 10);
  for (const attr of commonAttrs) {
    md.appendMarkdown(`- \`${attr.name}\`: ${attr.description}\n`);
  }

  if (tag.attributes.length > 10) {
    md.appendMarkdown(`- 等 ${tag.attributes.length} 个属性...\n`);
  }

  return md;
}

function buildAttributeHoverContent(attr: { name: string; description: string; type?: string; defaultValue?: string; values?: string[] }): vscode.MarkdownString {
  const md = new vscode.MarkdownString();
  md.appendMarkdown(`**${attr.name}**\n\n`);
  md.appendMarkdown(`${attr.description}\n\n`);

  if (attr.type) {
    md.appendMarkdown(`- **类型**: \`${attr.type}\`\n`);
  }
  if (attr.defaultValue !== undefined) {
    md.appendMarkdown(`- **默认值**: \`${attr.defaultValue}\`\n`);
  }
  if (attr.values && attr.values.length > 0) {
    md.appendMarkdown(`- **可选值**: ${attr.values.map(v => `\`${v}\``).join(', ')}\n`);
  }

  return md;
}
