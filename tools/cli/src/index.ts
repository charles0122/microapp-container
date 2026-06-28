#!/usr/bin/env node
import { Command } from 'commander';
import { createCommand } from './commands/create';
import { buildCommand } from './commands/build';
import { devCommand } from './commands/dev';
import { previewCommand } from './commands/preview';
import { configCommand } from './commands/config';
import { logger } from './utils/logger';

const program = new Command();

program
  .name('microapp')
  .description('MicroApp CLI - 小程序开发工具')
  .version('1.0.0', '-v, --version', '输出版本号')
  .alias('mp')
  .usage('<command> [options]');

program.addCommand(createCommand);
program.addCommand(buildCommand);
program.addCommand(devCommand);
program.addCommand(previewCommand);
program.addCommand(configCommand);

program.on('command:*', (commands) => {
  logger.error(`未知命令: ${commands[0]}`);
  console.log('');
  console.log('  使用 --help 查看可用命令');
  console.log('');
  process.exit(1);
});

program.parse(process.argv);

if (!process.argv.slice(2).length) {
  program.outputHelp();
}
