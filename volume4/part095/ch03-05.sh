# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.3 Syntax Check
# Run on: VM 230
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== PYTHON SYNTAX CHECK ====="
runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

files = [
    Path("app/services/readiness.py"),
    Path("app/services/dependency_monitor.py"),
    Path("app/main.py"),
    Path("app/api/dependencies.py"),
    Path("app/services/dependency_history.py"),
    Path("app/services/notification_outbox.py"),
    Path("app/cli/notification_worker.py"),
    Path("app/services/smtp_notification.py"),
    Path("app/core/config.py"),
    Path("app/services/notification_worker.py"),
    Path("app/agents/security_report.py"),
    Path("app/schemas/security_report.py"),
    Path("app/agents/security_analysis_orchestrator.py"),
    Path("app/schemas/security_analysis_response.py"),
]

failed = []
for path in files:
    try:
        compile(path.read_text(), str(path), "exec")
        print("OK:", path)
    except Exception as exc:
        failed.append((path, type(exc).__name__, str(exc)))
        print("FAIL:", path, type(exc).__name__, str(exc))

print("FILES_CHECKED:", len(files))
print("FAILURES:", len(failed))
raise SystemExit(1 if failed else 0)
PY
