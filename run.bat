@echo off
setlocal
cd /d "%~dp0backend"

if not exist "main.py" (
  echo [run.bat] 未找到 backend\main.py
  pause
  exit /b 1
)

set "HOST=127.0.0.1"
REM 默认 8787：8000 等在部分 Windows（Hyper-V / NAT）下会被保留，绑定会报 WinError 10013
if defined PORT (set "UVPORT=%PORT%") else (set "UVPORT=8787")

if /i "%NO_RELOAD%"=="1" (
  set "RELOAD_ARG="
) else (
  set "RELOAD_ARG=--reload"
)

echo Starting backend ^(serves API + frontend^) on http://%HOST%:%UVPORT%/
start "log-viewer2 uvicorn" cmd /k "cd /d ""%~dp0backend"" && python -m uvicorn main:app --host %HOST% --port %UVPORT% %RELOAD_ARG%"

echo Waiting for server...
timeout /t 2 /nobreak >nul

start "" "http://%HOST%:%UVPORT%/docs"
start "" "http://%HOST%:%UVPORT%/"

echo.
echo 已在新窗口启动服务；浏览器应已打开 OpenAPI ^(/docs^) 与首页 ^(/^)。
echo 关闭标题为 log-viewer2 uvicorn 的窗口即停止服务。
echo 换端口: set PORT=9000 ^&^& run.bat
echo 若仍报 10013: set NO_RELOAD=1 ^&^& run.bat  或  netsh interface ipv4 show excludedportrange protocol=tcp
endlocal
