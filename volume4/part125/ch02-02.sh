# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 2: A Run-Time Budget
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the patch target of the time budget tests
# Changes: only the shadow's tests/test_notification_worker.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_worker.py")
source = path.read_text()

old = '@patch.object(notification_worker.time, "monotonic",'
new = '@patch("time.monotonic",'

if source.count(old) != 2:
    raise SystemExit("Expected exactly two monotonic patch decorators")

path.write_text(source.replace(old, new))
print("MONOTONIC_PATCH_TARGETS_FIXED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v
