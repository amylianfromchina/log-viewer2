@echo off
REM 需在已安装 Git 且 PATH 可用的终端中运行（或先用 Git Bash /「Git CMD」打开再执行本脚本）
setlocal
cd /d "%~dp0.."
git add -A
git status
git commit -m "feat: log viewer with FastAPI and static frontend" -m "- APIs: GET /api/logs, GET /api/logs/{name} with configurable tail" -m "- Serve frontend/ as static files; OpenAPI (Swagger) at /docs" -m "- run.bat: uvicorn in new window, open /docs and /; default port 8787" -m "- Optional LOG_VIEWER_LOGS_DIR; .vscode UTF-8 terminal hints"
if errorlevel 1 (
  echo.
  echo 若提示未配置 user.name / user.email，请先: git config user.name ^&^& git config user.email
  pause
)
endlocal
