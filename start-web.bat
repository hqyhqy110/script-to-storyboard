@echo off
chcp 65001 >nul 2>&1
title 抓耳挠腮剧本制作 - Web 启动器

echo.
echo  ====================================
echo    🎭 抓耳挠腮剧本制作 - Web 版 🎭
echo  ====================================
echo.

cd /d "%~dp0"

:: ── 干掉旧进程，避免端口冲突 ──
echo  🔪 清理旧进程...

:: 杀掉占用 9000 端口的所有进程（含子进程树）
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":9000"') do (
    echo     杀掉 PID: %%a (端口 9000^)
    taskkill /F /T /PID %%a >nul 2>&1
)

:: 杀掉占用 5174 端口的所有进程（含子进程树）
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":5174"') do (
    echo     杀掉 PID: %%a (端口 5174^)
    taskkill /F /T /PID %%a >nul 2>&1
)

:: 等端口彻底释放（死等最多 10 秒，检查所有TCP状态非仅LISTENING）
echo     等待端口释放...
set /a retry=0
:wait_port
timeout /t 1 /nobreak >nul
set /a retry+=1
netstat -ano | findstr ":9000" >nul 2>&1
if %errorlevel% equ 0 if %retry% lss 10 goto wait_port
netstat -ano | findstr ":5174" >nul 2>&1
if %errorlevel% equ 0 if %retry% lss 10 goto wait_port

echo  ✅ 端口已释放
echo.

echo  🚀 启动 API 后端 + Vite 前端...
echo.
echo  🌐 浏览器打开: http://localhost:5174
echo  📡 API 后端: http://localhost:9000/api
echo  🛑 按 Ctrl+C 停止所有服务
echo.

npx concurrently --names "API,VITE" --prefix-colors "cyan,green" "node server.mjs" "npx vite --port 5174"
