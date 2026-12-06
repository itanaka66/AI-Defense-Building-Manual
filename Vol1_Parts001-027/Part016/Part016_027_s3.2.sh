python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/app/main.py")
s = p.read_text()

if "from app.api.wazuh import router as wazuh_router" in s:
    raise SystemExit("Wazuh router import already exists; no changes made")

s = s.replace(
    "from app.api.analysis import router as analysis_router\n",
    "from app.api.analysis import router as analysis_router\n"
    "from app.api.wazuh import router as wazuh_router\n",
    1,
)

s = s.replace(
    "app.include_router(analysis_router)\n",
    "app.include_router(analysis_router)\n"
    "app.include_router(wazuh_router)\n",
    1,
)

if "app.include_router(wazuh_router)" not in s:
    raise SystemExit("Router registration failed; no file written")

p.write_text(s)
print("WAZUH_ROUTER_REGISTERED")
PY
