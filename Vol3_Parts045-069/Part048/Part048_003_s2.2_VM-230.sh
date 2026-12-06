echo "===== APPLICATION IMPORT PATH AUDIT ====="

APP="/opt/ai-defense-manager"
VENV="$APP/venv"

echo "--- Import from project root ---"
cd "$APP" && "$VENV/bin/python" - <<'PY'
import importlib
import sys

print("PYTHON_EXECUTABLE=" + sys.executable)
print("WORKING_DIRECTORY=" + __import__("os").getcwd())

modules = [
    "app",
    "app.main",
    "app.schemas.security_event",
    "app.schemas.analysis_proposal",
    "app.services.event_sanitizer",
    "app.services.wazuh_relay",
    "app.services.ai_analysis",
]

for name in modules:
    try:
        importlib.import_module(name)
        print(f"IMPORT={name}:PASS")
    except Exception as exc:
        print(f"IMPORT={name}:FAIL:{type(exc).__name__}")
PY

echo
echo "--- Systemd application execution context ---"
systemctl show ai-defense-manager.service \
  --property=WorkingDirectory \
  --property=User \
  --property=Group \
  --property=ExecStart \
  --no-pager

echo
echo "--- Standard unittest availability ---"
"$VENV/bin/python" -m unittest --help >/dev/null 2>&1
if [ "$?" -eq 0 ]; then
  echo "UNITTEST=AVAILABLE"
else
  echo "UNITTEST=UNAVAILABLE"
fi

echo
echo "APPLICATION_FILES_MODIFIED=NO"
echo "PACKAGES_INSTALLED=NO"
echo "SERVICE_RESTARTED=NO"
