import { WxssRule, WxssDeclaration } from '../types';

class WxssParser {
  private input: string = '';
  private pos: number = 0;
  private length: number = 0;

  parse(input: string): WxssRule[] {
    this.input = input;
    this.pos = 0;
    this.length = input.length;
    const rules: WxssRule[] = [];

    while (this.pos < this.length) {
      this.skipWhitespaceAndComments();
      if (this.pos >= this.length) break;

      const rule = this.parseRule();
      if (rule) {
        rules.push(rule);
      } else {
        this.pos++;
      }
    }

    return rules;
  }

  private parseRule(): WxssRule | null {
    const selector = this.parseSelector();
    if (!selector) return null;

    this.skipWhitespaceAndComments();

    if (!this.startsWith('{')) return null;
    this.pos++;

    const declarations = this.parseDeclarations();

    this.skipWhitespaceAndComments();

    if (this.startsWith('}')) {
      this.pos++;
    }

    return {
      selector: selector.trim(),
      declarations,
    };
  }

  private parseSelector(): string {
    const start = this.pos;
    let braceCount = 0;

    while (this.pos < this.length) {
      const char = this.input[this.pos];

      if (char === '{') {
        if (braceCount === 0) break;
        braceCount++;
      } else if (char === '}') {
        braceCount--;
      }

      this.pos++;
    }

    return this.input.substring(start, this.pos).trim();
  }

  private parseDeclarations(): WxssDeclaration[] {
    const declarations: WxssDeclaration[] = [];

    while (this.pos < this.length) {
      this.skipWhitespaceAndComments();

      if (this.startsWith('}')) break;

      const declaration = this.parseDeclaration();
      if (declaration) {
        declarations.push(declaration);
      } else {
        this.pos++;
      }
    }

    return declarations;
  }

  private parseDeclaration(): WxssDeclaration | null {
    const property = this.parseProperty();
    if (!property) return null;

    this.skipWhitespaceAndComments();

    if (!this.startsWith(':')) return null;
    this.pos++;

    this.skipWhitespaceAndComments();

    const value = this.parseValue();

    return {
      property: property.trim(),
      value: value.trim(),
    };
  }

  private parseProperty(): string {
    const start = this.pos;
    while (this.pos < this.length && /[a-zA-Z0-9_-]/.test(this.input[this.pos])) {
      this.pos++;
    }
    return this.input.substring(start, this.pos);
  }

  private parseValue(): string {
    const start = this.pos;
    while (this.pos < this.length) {
      const char = this.input[this.pos];
      if (char === ';' || char === '}') break;
      this.pos++;
    }

    const value = this.input.substring(start, this.pos);

    if (this.startsWith(';')) {
      this.pos++;
    }

    return value;
  }

  private skipWhitespaceAndComments(): void {
    while (this.pos < this.length) {
      if (/\s/.test(this.input[this.pos])) {
        this.pos++;
      } else if (this.startsWith('/*')) {
        this.skipComment();
      } else {
        break;
      }
    }
  }

  private skipComment(): void {
    if (!this.startsWith('/*')) return;
    this.pos += 2;

    while (this.pos < this.length && !this.startsWith('*/')) {
      this.pos++;
    }

    if (this.startsWith('*/')) {
      this.pos += 2;
    }
  }

  private startsWith(str: string): boolean {
    return this.input.substring(this.pos, this.pos + str.length) === str;
  }
}

export function parseWxss(input: string): WxssRule[] {
  const parser = new WxssParser();
  return parser.parse(input);
}

export function compileWxss(input: string): string {
  const rules = parseWxss(input);
  return JSON.stringify(rules, null, 2);
}
