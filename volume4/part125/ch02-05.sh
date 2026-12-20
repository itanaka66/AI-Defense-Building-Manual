# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 2: A Run-Time Budget
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the elapsed time in the time budget test
# Changes: only the shadow's tests/test_notification_worker.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_worker.py")
source = path.read_text()

old = '@patch("time.monotonic", side_effect=[0, 0, 30])'
new = '@patch("time.monotonic", side_effect=[0, 0, 70])'

if source.count(old) != 1:
    raise SystemExit("Expected monotonic sequence not found uniquely")

path.write_text(source.replace(old, new))
print("RUNTIME_BUDGET_TEST_CLOCK_FIXED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v
