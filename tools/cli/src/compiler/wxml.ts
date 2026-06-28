import { WxmlNode } from '../types';

class WxmlParser {
  private input: string = '';
  private pos: number = 0;
  private length: number = 0;

  parse(input: string): WxmlNode[] {
    this.input = input;
    this.pos = 0;
    this.length = input.length;
    const nodes: WxmlNode[] = [];

    while (this.pos < this.length) {
      this.skipWhitespace();
      if (this.pos >= this.length) break;

      if (this.startsWith('<!--')) {
        const comment = this.parseComment();
        if (comment) nodes.push(comment);
      } else if (this.startsWith('</')) {
        break;
      } else if (this.startsWith('<')) {
        const element = this.parseElement();
        if (element) nodes.push(element);
      } else {
        const text = this.parseText();
        if (text && text.content && text.content.trim()) {
          nodes.push(text);
        }
      }
    }

    return nodes;
  }

  private parseElement(): WxmlNode | null {
    if (!this.startsWith('<')) return null;
    this.pos++;

    const tag = this.parseTagName();
    if (!tag) return null;

    const attrs = this.parseAttributes();

    this.skipWhitespace();

    if (this.startsWith('/>')) {
      this.pos += 2;
      return {
        type: 'element',
        tag,
        attrs,
        children: [],
      };
    }

    if (this.startsWith('>')) {
      this.pos++;
      const children = this.parseChildren(tag);
      return {
        type: 'element',
        tag,
        attrs,
        children,
      };
    }

    return null;
  }

  private parseTagName(): string {
    const start = this.pos;
    while (this.pos < this.length && /[a-zA-Z0-9_-]/.test(this.input[this.pos])) {
      this.pos++;
    }
    return this.input.substring(start, this.pos);
  }

  private parseAttributes(): Record<string, string> {
    const attrs: Record<string, string> = {};

    while (this.pos < this.length) {
      this.skipWhitespace();
      if (this.startsWith('>') || this.startsWith('/>') || this.startsWith('<')) break;

      const name = this.parseAttrName();
      if (!name) break;

      let value = '';
      this.skipWhitespace();
      if (this.startsWith('=')) {
        this.pos++;
        this.skipWhitespace();
        value = this.parseAttrValue();
      }

      attrs[name] = value;
    }

    return attrs;
  }

  private parseAttrName(): string {
    const start = this.pos;
    while (this.pos < this.length && /[a-zA-Z0-9_:-]/.test(this.input[this.pos])) {
      this.pos++;
    }
    return this.input.substring(start, this.pos);
  }

  private parseAttrValue(): string {
    if (this.pos >= this.length) return '';

    const quote = this.input[this.pos];
    if (quote === '"' || quote === "'") {
      this.pos++;
      const start = this.pos;
      while (this.pos < this.length && this.input[this.pos] !== quote) {
        this.pos++;
      }
      const value = this.input.substring(start, this.pos);
      if (this.pos < this.length) this.pos++;
      return value;
    }

    const start = this.pos;
    while (this.pos < this.length && !/\s|>|\/>/.test(this.input[this.pos])) {
      this.pos++;
    }
    return this.input.substring(start, this.pos);
  }

  private parseChildren(parentTag: string): WxmlNode[] {
    const children: WxmlNode[] = [];

    while (this.pos < this.length) {
      this.skipWhitespace();
      if (this.pos >= this.length) break;

      if (this.startsWith(`</${parentTag}`)) {
        this.skipUntil('>');
        if (this.startsWith('>')) this.pos++;
        break;
      }

      if (this.startsWith('<!--')) {
        const comment = this.parseComment();
        if (comment) children.push(comment);
      } else if (this.startsWith('<')) {
        const element = this.parseElement();
        if (element) children.push(element);
      } else {
        const text = this.parseText();
        if (text && text.content && text.content.trim()) {
          children.push(text);
        }
      }
    }

    return children;
  }

  private parseText(): WxmlNode | null {
    const start = this.pos;
    while (this.pos < this.length && !this.startsWith('<')) {
      this.pos++;
    }
    const content = this.input.substring(start, this.pos).trim();
    if (!content) return null;
    return {
      type: 'text',
      content,
    };
  }

  private parseComment(): WxmlNode | null {
    if (!this.startsWith('<!--')) return null;
    this.pos += 4;

    const start = this.pos;
    while (this.pos < this.length && !this.startsWith('-->')) {
      this.pos++;
    }

    const content = this.input.substring(start, this.pos);
    if (this.startsWith('-->')) this.pos += 3;

    return {
      type: 'comment',
      content,
    };
  }

  private skipWhitespace(): void {
    while (this.pos < this.length && /\s/.test(this.input[this.pos])) {
      this.pos++;
    }
  }

  private startsWith(str: string): boolean {
    return this.input.substring(this.pos, this.pos + str.length) === str;
  }

  private skipUntil(str: string): void {
    while (this.pos < this.length && !this.startsWith(str)) {
      this.pos++;
    }
  }
}

export function parseWxml(input: string): WxmlNode[] {
  const parser = new WxmlParser();
  return parser.parse(input);
}

export function compileWxml(input: string): string {
  const ast = parseWxml(input);
  return JSON.stringify(ast, null, 2);
}
