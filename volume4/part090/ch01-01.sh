# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 1: Building the Sending Component and the Worker
# Section: 1.1 Checking the Current Design
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== APPLICATION SETTINGS ====="
sed -n '1,220p' app/core/config.py

echo
echo "===== OUTBOX IMPLEMENTATION ====="
sed -n '1,280p' app/services/notification_outbox.py

echo
echo "===== DEPENDENCY HISTORY RETURN STRUCTURE ====="
sed -n '130,190p' app/services/dependency_history.py

echo
echo "===== PROJECT ROOT FILES ====="
find . -maxdepth 2 -type f \
  \( -name 'pyproject.toml' -o -name 'requirements*.txt' \
     -o -name 'pytest.ini' -o -name 'alembic.ini' \) \
  -print

echo
echo "===== INSTALLED SMTP LIBRARIES ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from importlib.util import find_spec
for name in ("aiosmtplib", "pytest", "pydantic_settings"):
    print(f"{name}: {'installed' if find_spec(name) else 'not installed'}")
PY

echo
echo "===== CONFIGURATION FILE NAMES ONLY ====="
find /etc/ai-defense-manager -maxdepth 2 -type f \
  -printf '%M %u:%g %p\n' 2>/dev/null
