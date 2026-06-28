import chalk from 'chalk';

class Logger {
  private prefix = '[microapp]';

  info(msg: string): void {
    console.log(chalk.blue(`${this.prefix} ${msg}`));
  }

  success(msg: string): void {
    console.log(chalk.green(`${this.prefix} ${msg}`));
  }

  warning(msg: string): void {
    console.log(chalk.yellow(`${this.prefix} ⚠️  ${msg}`));
  }

  error(msg: string): void {
    console.error(chalk.red(`${this.prefix} ❌ ${msg}`));
  }

  debug(msg: string): void {
    if (process.env.DEBUG) {
      console.log(chalk.gray(`${this.prefix} [debug] ${msg}`));
    }
  }
}

export const logger = new Logger();
