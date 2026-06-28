# 贡献指南

感谢您考虑为 MicroApp Container 项目做出贡献！我们欢迎任何形式的贡献，包括但不限于：

- 🐛 提交 Bug 报告
- 💡 提出新功能建议
- 📝 改进文档
- 🔧 提交代码修复
- 🎨 添加新功能
- 🌍 翻译文档

## 开发流程

### 1. 环境准备

确保您的开发环境满足以下要求：

- Node.js >= 18.0.0
- npm >= 9.0.0 或 yarn >= 1.22.0
- Git >= 2.30.0
- Docker >= 20.10.0 (可选，用于本地测试)

### 2. 克隆项目

```bash
git clone https://github.com/your-org/microapp-container.git
cd microapp-container
```

### 3. 安装依赖

```bash
npm install
# 或使用 yarn
yarn install
```

### 4. 启动开发环境

```bash
# 启动所有服务
npm run dev

# 或分别启动
npm run dev:web       # 启动 Web 应用
npm run dev:services  # 启动后端服务
```

### 5. 运行测试

```bash
# 运行所有测试
npm test

# 运行测试并生成覆盖率报告
npm run test:coverage
```

## 项目结构

请参考 [README.md](README.md) 中的项目结构说明，了解各个模块的组织方式。

## 开发规范

### 代码风格

我们使用以下工具确保代码质量：

- **ESLint**: JavaScript/TypeScript 代码检查
- **Prettier**: 代码格式化
- **TypeScript**: 类型检查

提交代码前，请运行：

```bash
npm run lint        # 检查代码风格
npm run lint:fix    # 自动修复风格问题
npm run format      # 格式化代码
```

### Git Commit 规范

我们使用 [Conventional Commits](https://www.conventionalcommits.org/) 规范：

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Type 类型**：
- `feat`: 新功能
- `fix`: Bug 修复
- `docs`: 文档更新
- `style`: 代码格式（不影响代码运行的变动）
- `refactor`: 重构（既不是新增功能，也不是修改 bug 的代码变动）
- `perf`: 性能优化
- `test`: 增加测试
- `chore`: 构建过程或辅助工具的变动
- `revert`: 回滚

**示例**：
```
feat(sdk): add iOS SDK support for mini-program runtime

Add initial implementation of iOS SDK with JavaScriptCore engine
integration and basic API bridge support.

Closes #123
```

### 分支管理

- `main`: 主分支，稳定版本
- `develop`: 开发分支，集成最新功能
- `feature/*`: 功能分支
- `bugfix/*`: Bug 修复分支
- `release/*`: 发布分支

### Pull Request 流程

1. Fork 项目到您的 GitHub 账号
2. 创建功能分支 (`git checkout -b feature/amazing-feature`)
3. 提交更改 (`git commit -m 'feat: add amazing feature'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 创建 Pull Request

**Pull Request 要求**：
- 清晰描述 PR 的目的和实现方式
- 添加相关测试
- 更新相关文档
- 确保所有测试通过
- 代码符合项目的风格规范

## 测试规范

### 单元测试

- 所有新功能必须包含单元测试
- Bug 修复应包含回归测试
- 测试覆盖率应达到 80% 以上

### 测试命名

```typescript
describe('功能模块名称', () => {
  it('应该正确执行某个操作', () => {
    // 测试代码
  });
});
```

### 测试组织

- 单元测试放在 `__tests__` 目录或 `*.test.ts` 文件中
- 集成测试放在 `tests/integration` 目录
- E2E 测试放在 `tests/e2e` 目录

## 文档规范

### 文档类型

- **API 文档**: 位于 `docs/api-reference`
- **开发指南**: 位于 `docs/guides`
- **架构文档**: 位于 `docs/architecture`

### 文档要求

- 使用清晰的标题和段落结构
- 包含代码示例和截图（如有必要）
- 保持语言一致（中文或英文）
- 定期更新，确保与代码同步

## 版本发布

我们使用 Lerna 管理多包版本：

- 遵循 Semantic Versioning 规范
- 自动生成 CHANGELOG
- 使用 Lerna 进行版本管理

## 问题反馈

### Bug 报告

提交 Bug 时，请包含以下信息：

- Bug 描述和重现步骤
- 预期行为和实际行为
- 环境信息（操作系统、Node.js 版本等）
- 错误日志和截图

### 功能建议

提交功能建议时，请包含：

- 功能描述和使用场景
- 实现方案的初步想法
- 对现有功能的影响评估

## 社区准则

### 行为准则

- 尊重所有贡献者
- 包容不同的观点和经验
- 专注于对社区最有利的事情
- 保持友好和建设性的交流

### 获取帮助

- GitHub Discussions: 问题讨论
- GitHub Issues: Bug 报告和功能建议
- 邮件: microapp@example.com

## 许可证

通过向本项目提交贡献，您同意您的贡献将根据 Apache 2.0 许可证进行许可。

---

再次感谢您的贡献！让我们一起构建更好的小程序容器平台！ 🚀