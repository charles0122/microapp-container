import * as vscode from 'vscode';
import { wxssProperties } from '../data/wxssData';
import { logger } from '../utils/logger';

export function registerWxssCompletion(context: vscode.ExtensionContext) {
  logger.info('注册 WXSS 智能提示');

  const propertyCompletionProvider = vscode.languages.registerCompletionItemProvider(
    'wxss',
    {
      provideCompletionItems(document: vscode.TextDocument, position: vscode.Position, token: vscode.CancellationToken, context: vscode.CompletionContext) {
        const lineText = document.lineAt(position).text;
        const textBeforeCursor = lineText.substring(0, position.character);

        if (isInPropertyName(textBeforeCursor)) {
          return providePropertyCompletions();
        }

        if (isInPropertyValue(textBeforeCursor)) {
          const propertyName = getCurrentPropertyName(lineText);
          if (propertyName) {
            return providePropertyValueCompletions(propertyName);
          }
        }

        return undefined;
      }
    }
  );

  context.subscriptions.push(propertyCompletionProvider);
}

function isInPropertyName(text: string): boolean {
  const colonIndex = text.lastIndexOf(':');
  const semicolonIndex = text.lastIndexOf(';');
  const braceIndex = text.lastIndexOf('{');

  if (colonIndex === -1) {
    return true;
  }

  if (semicolonIndex > colonIndex || braceIndex > colonIndex) {
    return true;
  }

  return false;
}

function isInPropertyValue(text: string): boolean {
  const colonIndex = text.lastIndexOf(':');
  const semicolonIndex = text.lastIndexOf(';');
  const braceIndex = text.lastIndexOf('{');

  if (colonIndex === -1) {
    return false;
  }

  if (semicolonIndex > colonIndex || braceIndex > colonIndex) {
    return false;
  }

  return true;
}

function getCurrentPropertyName(lineText: string): string | null {
  const match = lineText.match(/([a-zA-Z-]+)\s*:/);
  return match ? match[1] : null;
}

function providePropertyCompletions(): vscode.CompletionItem[] {
  return wxssProperties.map(prop => {
    const item = new vscode.CompletionItem(prop.name, vscode.CompletionItemKind.Property);
    item.detail = 'WXSS Property';
    item.documentation = buildPropertyDocumentation(prop);
    item.insertText = `${prop.name}: `;
    return item;
  });
}

function providePropertyValueCompletions(propertyName: string): vscode.CompletionItem[] {
  const prop = wxssProperties.find(p => p.name === propertyName);
  if (!prop || !prop.values) {
    return [];
  }

  return prop.values.map(value => {
    const item = new vscode.CompletionItem(value, vscode.CompletionItemKind.Value);
    item.detail = 'WXSS Value';
    item.insertText = value;
    return item;
  });
}

function buildPropertyDocumentation(prop: { name: string; description: string; values?: string[]; defaultValue?: string }): vscode.MarkdownString {
  const md = new vscode.MarkdownString();
  md.appendMarkdown(`**${prop.name}**\n\n`);
  md.appendMarkdown(`${prop.description}\n\n`);

  if (prop.defaultValue !== undefined) {
    md.appendMarkdown(`- **默认值**: \`${prop.defaultValue}\`\n`);
  }
  if (prop.values && prop.values.length > 0) {
    md.appendMarkdown(`- **可选值**: ${prop.values.map(v => `\`${v}\``).join(', ')}\n`);
  }

  return md;
}
