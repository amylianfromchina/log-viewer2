"""Log viewer API + static frontend."""

from __future__ import annotations

import os
from collections import deque
from pathlib import Path

from fastapi import FastAPI, HTTPException, Query
from fastapi.staticfiles import StaticFiles

_project_root = Path(__file__).resolve().parent.parent


def _logs_dir() -> Path:
    override = os.environ.get("LOG_VIEWER_LOGS_DIR", "").strip()
    if override:
        return Path(override).resolve()
    return (_project_root / "logs").resolve()


def _safe_log_file(name: str) -> Path | None:
    if not name or name != Path(name).name:
        return None
    base = _logs_dir()
    candidate = (base / name).resolve()
    if not candidate.is_file():
        return None
    if not candidate.is_relative_to(base):
        return None
    return candidate


app = FastAPI(title="log-viewer2")


@app.get("/api/logs")
def api_list_logs() -> dict:
    base = _logs_dir()
    if not base.is_dir():
        return {"files": []}
    files = []
    for p in sorted(base.iterdir()):
        if p.is_file():
            st = p.stat()
            files.append({"name": p.name, "size": st.st_size})
    return {"files": files}


@app.get("/api/logs/{name}")
def api_log_content(
    name: str,
    tail: int = Query(10_000, ge=1, le=100_000, description="Max lines from end of file"),
) -> dict:
    path = _safe_log_file(name)
    if path is None:
        raise HTTPException(status_code=404, detail="Log not found")
    dq: deque[str] = deque(maxlen=tail)
    with path.open("r", encoding="utf-8", errors="replace") as f:
        for line in f:
            dq.append(line.rstrip("\r\n"))
    return {"name": name, "lines": list(dq)}


_frontend_dir = _project_root / "frontend"
app.mount(
    "/",
    StaticFiles(directory=str(_frontend_dir), html=True),
    name="frontend",
)


if __name__ == "__main__":
    import uvicorn

    _port = int(os.environ.get("PORT", "8787"))
    print(
        f"Log viewer: http://127.0.0.1:{_port}/\n"
        "保持本窗口运行；换端口可设置环境变量 PORT（默认 8787，避免与系统保留的 8000 冲突）。\n"
        "也可: python -m uvicorn main:app --host 127.0.0.1 --port 8787 --reload"
    )
    uvicorn.run(app, host="127.0.0.1", port=_port, reload=False)
