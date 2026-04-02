# 默认 8787，避免部分 Windows 上 8000 被保留导致 WinError 10013
Set-Location $PSScriptRoot
$port = if ($env:PORT) { $env:PORT } else { "8787" }
python -m uvicorn main:app --host 127.0.0.1 --port $port --reload
