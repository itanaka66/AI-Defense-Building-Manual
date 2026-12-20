# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 3: Making the Lease 180 Seconds
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: extend the notification lease from 120 to 180 seconds
# Changes: only the shadow's app/services/notification_worker.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/notification_worker.py \
  /var/tmp/notification_worker.py.before_lease_180

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/notification_worker.py")
source = path.read_text()

old = "db_path, _now(), limit=1, lease_seconds=120"
new = "db_path, _now(), limit=1, lease_seconds=180"

if source.count(old) != 1:
    raise SystemExit("Expected lease_seconds=120 call not found uniquely")

path.write_text(source.replace(old, new, 1))
print("NOTIFICATION_LEASE_EXTENDED_TO_180_SECONDS")
PY

grep -n -A2 -B2 'lease_seconds=' app/services/notification_worker.py

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v
