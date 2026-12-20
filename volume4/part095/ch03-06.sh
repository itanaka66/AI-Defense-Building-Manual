# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.3 Syntax Check
# Run on: VM 230
# Script 6 of chapter 3 in this part

cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/dependency_monitor.py")
try:
    compile(path.read_text(), str(path), "exec")
    print("SYNTAX: OK")
    print("FILE:", path)
except Exception as exc:
    print("SYNTAX: FAIL")
    print(type(exc).__name__ + ":", str(exc))
    raise SystemExit(1)
PY
