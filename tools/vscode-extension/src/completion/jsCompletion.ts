import * as vscode from 'vscode';
import { wxApis } from '../data/wxApiData';
import { logger } from '../utils/logger';

export function registerJsCompletion(context: vscode.ExtensionContext) {
  logger.info('注册 JS API 智能提示');

  const apiCompletionProvider = vscode.languages.registerCompletionItemProvider(
    ['javascript', 'typescript'],
    {
      provideCompletionItems(document: vscode.TextDocument, position: vscode.Position, token: vscode.CancellationToken, context: vscode.CompletionContext) {
        const lineText = document.lineAt(position).text;
        const textBeforeCursor = lineText.substring(0, position.character);

        if (textBeforeCursor.endsWith('wx.')) {
          return provideWxApiCompletions();
        }

        const match = textBeforeCursor.match(/wx\.([a-zA-Z]*)$/);
        if (match) {
          return provideWxApiCompletions();
        }

        return undefined;
      }
    },
    '.'
  );

  context.subscriptions.push(apiCompletionProvider);
}

function provideWxApiCompletions(): vscode.CompletionItem[] {
  return wxApis.map(api => {
    const item = new vscode.CompletionItem(api.name, vscode.CompletionItemKind.Function);
    item.detail = `wx.${api.name}`;
    item.documentation = buildApiDocumentation(api);

    const params = api.params || [];
    const requiredParams = params.filter(p => p.required);
    const optionalParams = params.filter(p => !p.required);

    if (requiredParams.length > 0) {
      item.insertText = `${api.name}({\n  ${requiredParams.map(p => `${p.name}: $0`).join(',\n  ')}\n});`;
    } else if (optionalParams.length > 0) {
      item.insertText = `${api.name}({\n  $0\n});`;
    } else {
      item.insertText = `${api.name}();`;
    }

    return item;
  });
}

function buildApiDocumentation(api: { name: string; description: string; category: string; params?: { name: string; type: string; description: string; required?: boolean; values?: string[] }[]; returns?: string; example?: string }): vscode.MarkdownString {
  const md = new vscode.MarkdownString();
  md.appendMarkdown(`**wx.${api.name}**\n\n`);
  md.appendMarkdown(`${api.description}\n\n`);
  md.appendMarkdown(`- **分类**: \`${api.category}\`\n`);

  if (api.params && api.params.length > 0) {
    md.appendMarkdown('\n**参数**:\n\n');
    for (const param of api.params) {
      const required = param.required ? ' (必填)' : ' (可选)';
      md.appendMarkdown(`- \`${param.name}\` - ${param.type}${required}: ${param.description}\n`);
      if (param.values && param.values.length > 0) {
        md.appendMarkdown(`  - 可选值: ${param.values.map(v => `\`${v}\``).join(', ')}\n`);
      }
    }
  }

  if (api.returns) {
    md.appendMarkdown(`\n- **返回值**: \`${api.returns}\`\n`);
  }

  if (api.example) {
    md.appendMarkdown('\n**示例**:\n\n');
    md.appendCodeblock(api.example, 'javascript');
  }

  return md;
}
