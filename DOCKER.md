# Docker 部署指南

本文档介绍如何使用 Docker 部署 Time MCP 服务器。

## 前置要求

- Docker 20.10+ 
- Docker Compose 2.0+（如果使用 docker-compose）

## 快速开始

### 方式一：使用 Docker Compose（推荐）

这是最简单的部署方式，推荐用于生产环境。

#### 1. 启动服务

**首次启动或部署最新代码：**

```bash
# 重新构建镜像并启动服务（推荐，确保使用最新代码）
docker-compose up -d --build
```

**如果镜像已存在且代码未变更：**

```bash
docker-compose up -d
```

> **注意**：如果代码有更新，必须使用 `--build` 参数重新构建镜像，否则会使用缓存的旧镜像。

#### 2. 查看日志

```bash
docker-compose logs -f
```

#### 3. 停止服务

```bash
docker-compose down
```

#### 4. 重启服务

```bash
docker-compose restart
```

#### 5. 查看服务状态

```bash
docker-compose ps
```

### 方式二：使用 Docker 命令

#### 1. 构建镜像

```bash
docker build -t time-mcp .
```

#### 2. 运行容器

```bash
docker run -d \
  --name time-mcp \
  -p 10010:10010 \
  -e TRANSPORT=http \
  -e PORT=10010 \
  -e HOST=0.0.0.0 \
  -e MCP_PATH=/mcp \
  --restart unless-stopped \
  time-mcp
```

#### 3. 查看日志

```bash
docker logs -f time-mcp
```

#### 4. 停止容器

```bash
docker stop time-mcp
```

#### 5. 删除容器

```bash
docker rm time-mcp
```

## 验证部署

### 检查容器状态

```bash
# 使用 docker-compose
docker-compose ps

# 使用 docker 命令
docker ps | grep time-mcp
```

### 检查健康状态

```bash
# 使用 docker-compose
docker-compose ps

# 使用 docker 命令
docker inspect time-mcp | grep -A 10 Health
```

### 测试 API 端点

```bash
# 测试服务器是否响应
curl http://localhost:10010/mcp

# 或者使用浏览器访问
# http://localhost:10010/mcp
```

## 配置说明

### 环境变量

| 变量名 | 说明 | 默认值 | 必需 |
|--------|------|--------|------|
| `TRANSPORT` | 传输模式 | `http` | 是 |
| `PORT` | HTTP 端口 | `10010` | 否 |
| `HOST` | 监听地址 | `0.0.0.0` | 否 |
| `MCP_PATH` | API 路径 | `/mcp` | 否 |

### 端口配置

默认端口为 `10010`。如果需要修改端口，可以通过以下方式：

**使用 docker-compose.yml：**

```yaml
ports:
  - "自定义端口:10010"  # 例如 "8080:10010"
environment:
  - PORT=10010  # 容器内部端口保持不变
```

**使用 docker 命令：**

```bash
docker run -d \
  -p 自定义端口:10010 \
  -e PORT=10010 \
  time-mcp
```

### 自定义配置

如果需要自定义配置，可以编辑 `docker-compose.yml` 文件：

```yaml
services:
  time-mcp:
    ports:
      - "8080:10010"  # 修改外部端口
    environment:
      - PORT=10010
      - HOST=0.0.0.0
      - MCP_PATH=/api/mcp  # 修改 API 路径
```

## 生产环境部署建议

### 1. 使用 Docker Compose

Docker Compose 提供了更好的服务管理和配置管理。

### 2. 配置重启策略

默认配置为 `unless-stopped`，确保容器在意外停止后自动重启。

### 3. 健康检查

Docker Compose 配置中已包含健康检查，每 30 秒检查一次服务状态。

### 4. 日志管理

建议配置日志轮转，避免日志文件过大：

```yaml
services:
  time-mcp:
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```

### 5. 资源限制

可以添加资源限制：

```yaml
services:
  time-mcp:
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 256M
        reservations:
          cpus: '0.25'
          memory: 128M
```

## 常见问题

### 1. 代码更新未生效

**问题描述：**
运行 `docker-compose up -d` 后，代码更新没有生效，仍然使用的是旧版本。

**原因：**
Docker Compose 默认使用缓存的镜像，不会自动重新构建。

**解决方法：**
```bash
# 强制重新构建镜像并启动服务
docker-compose up -d --build

# 或者先构建再启动
docker-compose build
docker-compose up -d
```

**验证方法：**
```bash
# 查看镜像构建时间
docker images time-mcp

# 查看容器使用的镜像
docker inspect time-mcp | grep Image
```

### 2. 端口被占用

**错误信息：**
```
Error: listen EADDRINUSE: address already in use :::10010
```

**解决方法：**
- 检查端口占用：`lsof -i :10010` 或 `netstat -tulpn | grep 10010`
- 修改 docker-compose.yml 中的端口映射
- 停止占用端口的进程

### 3. 容器无法启动

**检查步骤：**
1. 查看容器日志：`docker-compose logs time-mcp`
2. 检查镜像是否正确构建：`docker images | grep time-mcp`
3. 检查 Dockerfile 是否有语法错误

### 4. 健康检查失败

**可能原因：**
- 服务启动时间较长，需要等待更长时间
- 端口配置不正确
- 服务内部错误

**解决方法：**
- 增加 `start_period` 时间
- 检查服务日志
- 手动测试 API 端点

### 5. 无法访问服务

**检查步骤：**
1. 确认容器正在运行：`docker ps`
2. 确认端口映射正确：`docker port time-mcp`
3. 检查防火墙设置
4. 确认 HOST 环境变量设置为 `0.0.0.0`（不是 `localhost`）

## 维护和管理

### 更新镜像

**方式一：一步完成（推荐）**

```bash
# 重新构建镜像并重启服务
docker-compose up -d --build
```

**方式二：分步执行**

```bash
# 重新构建镜像
docker-compose build

# 重启服务（使用新镜像）
docker-compose up -d
```

> **提示**：使用 `--build` 参数可以确保总是使用最新的代码构建镜像。

### 查看资源使用情况

```bash
docker stats time-mcp
```

### 进入容器调试

```bash
docker exec -it time-mcp sh
```

### 备份和恢复

**备份：**
```bash
# 导出镜像
docker save time-mcp > time-mcp-backup.tar

# 导出配置
docker-compose config > docker-compose-backup.yml
```

**恢复：**
```bash
# 导入镜像
docker load < time-mcp-backup.tar

# 使用备份的配置
docker-compose -f docker-compose-backup.yml up -d
```

## 与 LLM 应用集成

部署完成后，可以在 LLM 应用中通过 HTTP 方式连接到 MCP 服务器：

```
http://your-server-ip:10010/mcp
```

详细的使用方法请参考 [USAGE.md](./USAGE.md)。

## 相关文档

- [README.md](./README.md) - 项目概述和基本使用
- [USAGE.md](./USAGE.md) - 详细使用文档和集成示例
- [TECHNICAL_DESIGN.md](./TECHNICAL_DESIGN.md) - 技术设计文档

