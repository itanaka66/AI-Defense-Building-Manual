# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 3: Running It in Production
# Section: 3.1 Final Checks
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== SMTP CONFIGURATION (SAFE) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
p = Path("/etc/ai-defense-manager/smtp.env")
keys = (
    "AIDM_SMTP_ENABLED",
    "AIDM_SMTP_HOST",
    "AIDM_SMTP_PORT",
    "AIDM_SMTP_USERNAME",
    "AIDM_SMTP_FROM",
    "AIDM_SMTP_TO",
    "AIDM_SMTP_TIMEOUT_SECONDS",
    "AIDM_SMTP_TLS_SERVER_NAME",
)
values = {}
for line in p.read_text().splitlines():
    if "=" in line and not line.lstrip().startswith("#"):
        k, v = line.split("=", 1)
        values[k.strip()] = v.strip()

for key in keys:
    value = values.get(key, "<unset>")
    if key == "AIDM_SMTP_USERNAME" and value != "<unset>":
        value = "<configured>"
    print(f"{key}={value}")

print("PASSWORD_PRESENT:", bool(values.get("AIDM_SMTP_PASSWORD")))
print("ENV_FILE_MODE:", oct(p.stat().st_mode & 0o777))
print("ENV_FILE_OWNER_UID:", p.stat().st_uid)
print("ENV_FILE_OWNER_GID:", p.stat().st_gid)
PY

echo
echo "===== WORKER CLI HELP ====="
/opt/ai-defense-manager/venv/bin/python -m app.cli.notification_worker --help

echo
echo "===== EXISTING SYSTEMD UNITS ====="
systemctl cat ai-defense-dependency-monitor.service
systemctl cat ai-defense-dependency-monitor.timer

echo
echo "===== WORKER FILES ====="
ls -l app/cli/notification_worker.py app/services/notification_worker.py
namei -l /etc/ai-defense-manager/smtp.env
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== WORKER UNIT COLLISIONS ====="
for unit in ai-defense-notification-worker.service ai-defense-notification-worker.timer; do
    if systemctl list-unit-files --no-legend "$unit" | grep -q "$unit"; then
        echo "$unit: EXISTS"
    else
        echo "$unit: ABSENT"
    fi
done
