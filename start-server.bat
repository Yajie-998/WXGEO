@echo off
chcp 65001 >nul
title Wingeo Tools Server

REM ============================================================
REM  Wingeo Tools 一键启动（Windows，不含 Docker）
REM  前置条件：
REM    1. 已安装 Python 3.11+ 并加入 PATH
REM    2. 已安装 Node.js 18+ 并加入 PATH
REM    3. 首次运行前执行: pip install -r backend\requirements.txt
REM ============================================================

cd /d "%~dp0"

set "BASEDIR=%~dp0"
set "BASEDIR=%BASEDIR:~0,-1%"
set "DATABASE_URL=sqlite:///%BASEDIR:\=/%/data/wingeo.db"
if not exist data mkdir data

echo [Wingeo] 启动后端 (端口 18402)...
start "WINGEO-BACKEND" cmd /k "cd /d "%~dp0backend" && python -m uvicorn app.main:app --host 0.0.0.0 --port 18402 --log-level info"

echo [Wingeo] 等待后端就绪...
timeout /t 5 /nobreak >nul

echo [Wingeo] 启动前端静态服务 (端口 8080)...
cd /d "%~dp0node-proxy"
node server.js
