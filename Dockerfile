# 使用 Node.js 官方镜像作为基础镜像
FROM node:20-alpine AS builder

# 安装 pnpm
RUN npm install -g pnpm@10.26.2

# 设置工作目录
WORKDIR /app

# 复制 package.json 和 pnpm-lock.yaml
COPY package.json pnpm-lock.yaml ./

# 安装依赖
RUN pnpm install --frozen-lockfile

# 复制源代码
COPY . .

# 构建项目
RUN pnpm build

# 生产阶段
FROM node:20-alpine

# 安装 pnpm
RUN npm install -g pnpm@10.26.2

# 设置工作目录
WORKDIR /app

# 从构建阶段复制 package.json 和 pnpm-lock.yaml
COPY package.json pnpm-lock.yaml ./

# 只安装生产依赖
RUN pnpm install --frozen-lockfile --prod

# 从构建阶段复制构建产物
COPY --from=builder /app/dist ./dist

# 暴露端口 10010
EXPOSE 10010

# 启动应用
# 环境变量通过 docker-compose.yml 或 docker run 命令传入
CMD ["pnpm", "start:http"]

