const selectEl = document.getElementById("log-file");
const logBodyEl = document.getElementById("log-body");
const errorEl = document.getElementById("error");
const fileMetaEl = document.getElementById("file-meta");

function formatBytes(n) {
  if (n < 1024) return `${n} B`;
  if (n < 1024 * 1024) return `${(n / 1024).toFixed(1)} KB`;
  return `${(n / (1024 * 1024)).toFixed(1)} MB`;
}

function setError(msg) {
  if (msg) {
    errorEl.textContent = msg;
    errorEl.hidden = false;
  } else {
    errorEl.textContent = "";
    errorEl.hidden = true;
  }
}

async function loadFileList() {
  setError("");
  selectEl.innerHTML = "";
  const placeholder = document.createElement("option");
  placeholder.value = "";
  placeholder.textContent = "请选择…";
  selectEl.appendChild(placeholder);

  const res = await fetch("/api/logs");
  if (!res.ok) {
    setError(`无法获取日志列表（${res.status}）`);
    return;
  }
  const data = await res.json();
  const files = data.files ?? [];
  if (files.length === 0) {
    placeholder.textContent = "logs 目录下没有文件";
    logBodyEl.textContent = "在 logs/ 目录放入 .log 等文件后刷新页面。";
    return;
  }

  for (const f of files) {
    const opt = document.createElement("option");
    opt.value = f.name;
    opt.textContent = `${f.name} (${formatBytes(f.size)})`;
    opt.dataset.size = String(f.size);
    selectEl.appendChild(opt);
  }
  placeholder.textContent = "请选择…";
}

async function loadLogContent(name) {
  setError("");
  logBodyEl.textContent = "加载中…";
  fileMetaEl.hidden = true;

  const res = await fetch(
    `/api/logs/${encodeURIComponent(name)}?tail=10000`
  );
  if (!res.ok) {
    logBodyEl.textContent = "";
    setError(`无法读取「${name}」（${res.status}）`);
    return;
  }
  const data = await res.json();
  const lines = data.lines ?? [];
  logBodyEl.textContent = lines.join("\n");

  const opt = selectEl.selectedOptions[0];
  const size = opt?.dataset?.size;
  if (size) {
    fileMetaEl.textContent = `共 ${lines.length} 行（末尾最多 10000 行）· ${formatBytes(Number(size))}`;
    fileMetaEl.hidden = false;
  }
}

selectEl.addEventListener("change", () => {
  const name = selectEl.value;
  if (!name) {
    logBodyEl.textContent = "选择上方文件以查看内容。";
    fileMetaEl.hidden = true;
    return;
  }
  loadLogContent(name);
});

loadFileList().catch((e) => {
  setError(e instanceof Error ? e.message : String(e));
  logBodyEl.textContent = "";
});
