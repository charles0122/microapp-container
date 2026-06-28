import * as vscode from 'vscode';
import { wxmlTags, getTagByName, commonAttributes } from '../data/wxmlData';
import { WxmlAttribute } from '../types';
import { logger } from '../utils/logger';

export function registerWxmlCompletion(context: vscode.ExtensionContext) {
  logger.info('注册 WXML 智能提示');

  const tagCompletionProvider = vscode.languages.registerCompletionItemProvider(
    'wxml',
    {
      provideCompletionItems(document: vscode.TextDocument, position: vscode.Position, token: vscode.CancellationToken, context: vscode.CompletionContext) {
        const lineText = document.lineAt(position).text;
        const textBeforeCursor = lineText.substring(0, position.character);

        if (textBeforeCursor.endsWith('<')) {
          return provideTagCompletions();
        }

        const tagMatch = textBeforeCursor.match(/<([a-zA-Z][a-zA-Z0-9-]*)\s[^<]*$/);
        if (tagMatch) {
          const tagName = tagMatch[1];
          return provideAttributeCompletions(tagName);
        }

        const tagMatchNoSpace = textBeforeCursor.match(/<([a-zA-Z][a-zA-Z0-9-]*)$/);
        if (tagMatchNoSpace) {
          return provideTagCompletions();
        }

        return undefined;
      }
    },
    '<', ' ', '"', "'", '='
  );

  context.subscriptions.push(tagCompletionProvider);
}

function provideTagCompletions(): vscode.CompletionItem[] {
  return wxmlTags.map(tag => {
    const item = new vscode.CompletionItem(tag.name, vscode.CompletionItemKind.Class);
    item.detail = tag.description;
    item.documentation = new vscode.MarkdownString(`**${tag.name}**\n\n${tag.description}`);
    item.insertText = tag.name;
    return item;
  });
}

function provideAttributeCompletions(tagName: string): vscode.CompletionItem[] {
  const tag = getTagByName(tagName);
  const attributes: WxmlAttribute[] = tag ? tag.attributes : commonAttributes as WxmlAttribute[];

  return attributes.map(attr => {
    const item = new vscode.CompletionItem(attr.name, vscode.CompletionItemKind.Field);
    item.detail = attr.type || 'string';
    item.documentation = buildAttributeDocumentation(attr);

    if (attr.values && attr.values.length > 0) {
      item.insertText = `${attr.name}="${attr.values[0]}"`;
    } else if (attr.type === 'boolean') {
      item.insertText = `${attr.name}="true"`;
    } else {
      item.insertText = `${attr.name}=""`;
    }

    return item;
  });
}

function buildAttributeDocumentation(attr: { name: string; description: string; type?: string; defaultValue?: string; values?: string[] }): vscode.MarkdownString {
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
