# Wingeo Tools — 服务器部署版

这是 Wingeo Tools 的**服务器部署专用包**：程序与数据均为**初始状态**（空数据库、无任何项目/Key/记录），首次启动时自动建库。

## 包内容

```
wingeo-server/
├── backend/            # FastAPI 后端源码（Python 3.11+）
├── frontend/           # 前端静态站点（Next.js 静态导出，同源 API 模式）
├── nginx/default.conf  # nginx 配置（Docker 镜像内使用）
├── node-proxy/         # 免依赖 Node 静态服务 + API 反向代理（无 Docker 方案）
├── data/               # 数据目录（SQLite 数据库在此生成；备份这里即可）
├── docker-compose.yml  # Docker 一键部署
├── .env.example        # 环境变量模板
├── start-server.bat    # Windows 一键启动（免 Docker）
├── start-server.sh     # Linux/macOS 一键启动（免 Docker）
└── README.md
```

## 方式一：Docker Compose（推荐）

要求：已安装 Docker 与 Docker Compose。

```bash
cd wingeo-server
cp .env.example .env        # 按需填写 AI Key（可留空）
docker compose up -d --build
```

启动后访问 `http://服务器IP:8080`（端口由 `.env` 中 `FRONTEND_PORT` 控制）。

- 数据库：SQLite，存储于 Docker 卷 `backend-data`（持久化，重建容器不丢数据）
- 停止：`docker compose down`
- 查看日志：`docker compose logs -f backend`

## 方式二：免 Docker 直接运行

### Windows
1. 安装 Python 3.11+、Node.js 18+
2. 首次运行前安装后端依赖：
   ```bat
   cd backend
   pip install -r requirements.txt
   cd ..
   ```
3. 双击 `start-server.bat`

### Linux / macOS
```bash
pip install -r backend/requirements.txt
chmod +x start-server.sh
./start-server.sh
```

启动后访问 `http://服务器IP:8080`。

## 首次使用

1. 打开页面 → 注册一个账号（任意用户名+密码）
2. 进入「设置 → API Key」配置 DeepSeek / Kimi / 千问 / 豆包等平台的 Key
   （也可在 `.env` 中预填，两种方式等效）
3. 创建项目，开始使用关键词、内容创作、审计、GEO 报告等模块

## 数据初始化 / 重置

- **初始状态**：首次启动自动在 `data/wingeo.db` 建库，无任何预置数据
- **清空重来**：前端「设置 → 重置数据」，或停止服务后删除 `data/wingeo.db*` 再重启
- **备份**：直接备份 `data/` 目录（Docker 版：备份卷 `backend-data`）

## 架构说明

```
浏览器 ──> nginx / node-proxy (80/8080)
             ├── /            -> frontend 静态文件
             └── /api/*       -> backend FastAPI (18402, SQLite)
```

前端构建时已启用**同源 API 模式**（`NEXT_PUBLIC_API_BASE=/api/v1`），所有请求经由 nginx/node-proxy 转发到后端，无跨域问题，也不会探测本机端口。

## 常见问题

- **端口被占用**：修改 `docker-compose.yml` / `.env` 中的 `FRONTEND_PORT`；后端端口在启动命令中改
- **公网部署**：建议在前再放一层 nginx/caddy 做 HTTPS 反代
- **忘记密码 / 换账号**：重置数据（见上）或直接删库重启后重新注册
