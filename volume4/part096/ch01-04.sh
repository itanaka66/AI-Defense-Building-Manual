# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 1: Investigating What Needs Separating
# Section: 1.2 Processing at Startup and External Connections
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== CONFIGURATION FIELD NAMES ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.core.config import Settings
for name in sorted(Settings.model_fields):
    print(name)
PY

echo
echo "===== BACKGROUND WORKER STARTUP REFERENCES ====="
grep -RInE 'create_task|BackgroundTasks|notification_worker|start.*worker|asyncio\.create|APScheduler|scheduler' \
  app --include='*.py' 2>/dev/null | head -100

echo
echo "===== WAZUH AND SMTP CALL SITES ====="
grep -RInE 'fetch.*event|WazuhClient|SMTP\(|sendmail|send_message|notification_outbox|process.*outbox' \
  app --include='*.py' 2>/dev/null | head -100

echo
echo "===== RUNTIME WRITE LOCATIONS ====="
find /opt/ai-defense-manager -maxdepth 2 -type d \
  \( -name data -o -name logs -o -name cache -o -name __pycache__ \) \
  -printf '%M %u:%g %p\n' 2>/dev/null
