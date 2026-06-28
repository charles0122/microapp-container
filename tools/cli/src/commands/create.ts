import { Command } from 'commander';
import * as inquirer from 'inquirer';
import * as path from 'path';
import ora from 'ora';
import { logger } from '../utils/logger';
import { getTemplatesSync, copyTemplate, generateReadme } from '../utils/template';
import { fileExistsSync, writeFileSync, ensureDirSync } from '../utils/file';

export const createCommand = new Command('create')
  .description('创建新的小程序项目')
  .arguments('[project-name]')
  .option('-t, --template <template>', '指定项目模板')
  .option('-f, --force', '强制覆盖已存在的目录')
  .action(async (projectName, options) => {
    try {
      let name = projectName;
      let template = options.template;

      if (!name) {
        const answer = await inquirer.prompt([
          {
            type: 'input',
            name: 'projectName',
            message: '请输入项目名称:',
            default: 'my-microapp',
            validate: (input: string) => {
              if (!input.trim()) {
                return '项目名称不能为空';
              }
              return true;
            }
          }
        ]);
        name = answer.projectName;
      }

      const targetPath = path.resolve(process.cwd(), name);

      if (fileExistsSync(targetPath) && !options.force) {
        const answer = await inquirer.prompt([
          {
            type: 'confirm',
            name: 'overwrite',
            message: `目录 ${name} 已存在，是否覆盖？`,
            default: false
          }
        ]);
        if (!answer.overwrite) {
          logger.warning('已取消创建');
          return;
        }
      }

      if (!template) {
        const templates = getTemplatesSync();
        const choices = templates.map(t => ({
          name: `${t.name} - ${t.description}`,
          value: t.name
        }));

        const answer = await inquirer.prompt([
          {
            type: 'list',
            name: 'template',
            message: '请选择项目模板:',
            choices,
            default: 'default'
          }
        ]);
        template = answer.template;
      }

      const spinner = ora('正在创建项目...').start();

      try {
        await copyTemplate(template, targetPath, {
          projectName: name
        });

        const readme = await generateReadme(name, template);
        writeFileSync(path.join(targetPath, 'README.md'), readme);

        const packageJson = {
          name: name,
          version: '1.0.0',
          description: `MicroApp 小程序 - ${name}`,
          scripts: {
            dev: 'microapp dev',
            build: 'microapp build',
            preview: 'microapp preview'
          },
          devDependencies: {
            '@microapp/cli': '^1.0.0'
          }
        };
        writeFileSync(path.join(targetPath, 'package.json'), JSON.stringify(packageJson, null, 2));

        spinner.succeed('项目创建成功!');

        console.log('');
        logger.success(`项目 ${name} 已创建完成！`);
        console.log('');
        console.log('  进入项目目录:');
        console.log(`    cd ${name}`);
        console.log('');
        console.log('  安装依赖:');
        console.log('    npm install');
        console.log('');
        console.log('  启动开发:');
        console.log('    npm run dev');
        console.log('');

      } catch (err: any) {
        spinner.fail('项目创建失败');
        throw err;
      }

    } catch (err: any) {
      logger.error(`创建项目失败: ${err.message}`);
      process.exit(1);
    }
  });
