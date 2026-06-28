# MicroApp CLI

MicroApp 小程序开发命令行工具。

## 安装

```bash
npm install -g @microapp/cli
```

## 使用

### 创建项目

```bash
microapp create <project-name>
```

### 构建项目

```bash
microapp build
```

### 开发模式

```bash
microapp dev
```

### 预览小程序

```bash
microapp preview
```

### 配置管理

```bash
microapp config list
microapp config set <key> <value>
microapp config get <key>
```

## 命令

- `create` - 创建新的小程序项目
- `build` - 构建小程序
- `dev` - 启动开发服务器
- `preview` - 预览小程序
- `config` - 配置管理

## 模板

- `default` - 默认模板（Hello World）
- `todo` - Todo 待办清单模板

## License

MIT
