#!/bin/bash
# ============================================================
#  Wingeo Tools 一键启动（Linux / macOS，不含 Docker）
#  前置条件：
#    1. python3 (3.11+) 与 pip
#    2. node (18+)
#    3. 首次运行: pip install -r backend/requirements.txt
# ============================================================
set -e
cd "$(dirname "$0")"

mkdir -p data
export DATABASE_URL="sqlite:///$PWD/data/wingeo.db"

echo "[Wingeo] 启动后端 (端口 18402)..."
cd backend
python3 -m uvicorn app.main:app --host 0.0.0.0 --port 18402 --log-level info &
BACKEND_PID=$!
cd ..

sleep 5

cleanup() {
  echo "[Wingeo] 正在停止..."
  kill $BACKEND_PID 2>/dev/null || true
}
trap cleanup EXIT

echo "[Wingeo] 启动前端静态服务 (端口 ${FRONTEND_PORT:-8080})..."
cd node-proxy
PORT="${FRONTEND_PORT:-8080}" node server.js
