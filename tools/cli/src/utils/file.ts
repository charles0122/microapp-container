import * as fs from 'fs-extra';
import * as path from 'path';
import fg from 'fast-glob';

export async function fileExists(filePath: string): Promise<boolean> {
  try {
    await fs.access(filePath);
    return true;
  } catch {
    return false;
  }
}

export function fileExistsSync(filePath: string): boolean {
  return fs.existsSync(filePath);
}

export async function readFile(filePath: string, encoding: BufferEncoding = 'utf-8'): Promise<string> {
  return fs.readFile(filePath, encoding);
}

export function readFileSync(filePath: string, encoding: BufferEncoding = 'utf-8'): string {
  return fs.readFileSync(filePath, encoding);
}

export async function writeFile(filePath: string, content: string): Promise<void> {
  await fs.ensureDir(path.dirname(filePath));
  await fs.writeFile(filePath, content, 'utf-8');
}

export function writeFileSync(filePath: string, content: string): void {
  fs.ensureDirSync(path.dirname(filePath));
  fs.writeFileSync(filePath, content, 'utf-8');
}

export async function copyFile(src: string, dest: string): Promise<void> {
  await fs.ensureDir(path.dirname(dest));
  await fs.copy(src, dest);
}

export async function copyDir(src: string, dest: string): Promise<void> {
  await fs.ensureDir(dest);
  await fs.copy(src, dest);
}

export async function ensureDir(dirPath: string): Promise<void> {
  await fs.ensureDir(dirPath);
}

export function ensureDirSync(dirPath: string): void {
  fs.ensureDirSync(dirPath);
}

export async function removeFile(filePath: string): Promise<void> {
  await fs.remove(filePath);
}

export async function readJsonFile<T = any>(filePath: string): Promise<T> {
  const content = await readFile(filePath);
  return JSON.parse(content);
}

export function readJsonFileSync<T = any>(filePath: string): T {
  const content = readFileSync(filePath);
  return JSON.parse(content);
}

export async function writeJsonFile(filePath: string, data: any, pretty: boolean = true): Promise<void> {
  const content = pretty ? JSON.stringify(data, null, 2) : JSON.stringify(data);
  await writeFile(filePath, content);
}

export function writeJsonFileSync(filePath: string, data: any, pretty: boolean = true): void {
  const content = pretty ? JSON.stringify(data, null, 2) : JSON.stringify(data);
  writeFileSync(filePath, content);
}

export async function glob(pattern: string | string[], cwd?: string): Promise<string[]> {
  return fg(pattern, { cwd, absolute: true });
}

export function globSync(pattern: string | string[], cwd?: string): string[] {
  return fg.sync(pattern, { cwd, absolute: true });
}

export function getRelativePath(filePath: string, baseDir: string): string {
  return path.relative(baseDir, filePath).replace(/\\/g, '/');
}

export function resolvePath(...paths: string[]): string {
  return path.resolve(...paths);
}

export function joinPath(...paths: string[]): string {
  return path.join(...paths);
}

export function getDirname(filePath: string): string {
  return path.dirname(filePath);
}

export function getBasename(filePath: string, ext?: string): string {
  return path.basename(filePath, ext);
}

export function getExtname(filePath: string): string {
  return path.extname(filePath);
}
