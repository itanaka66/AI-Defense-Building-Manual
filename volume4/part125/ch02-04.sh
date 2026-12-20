# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 2: A Run-Time Budget
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a 90-second run budget and a remaining-time check before claim
# Changes: only the shadow's app/services/notification_worker.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/notification_worker.py \
  /var/tmp/notification_worker.py.before_runtime_budget

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/notification_worker.py")
source = path.read_text()

if "import time\n" in source:
    raise SystemExit("time import already exists")
if "WORKER_RUNTIME_BUDGET_SECONDS" in source:
    raise SystemExit("runtime budget already exists")

source = source.replace(
    "from pathlib import Path\n",
    "from pathlib import Path\nimport time\n",
    1,
)

source = source.replace(
    "\ndef _now() -> str:\n",
    "\nWORKER_RUNTIME_BUDGET_SECONDS = 90\nDB_FINALIZATION_RESERVE_SECONDS = 10\n\n\ndef _now() -> str:\n",
    1,
)

old = '''    claimed_count = 0
    sent = 0
    failed = 0
    unconfirmed = 0

    # Claim one event at a time so each lease starts immediately before
    # its SMTP attempt, rather than expiring while waiting in a batch.
    for _ in range(limit):
        claimed = claim_due_notifications(
'''

new = '''    claimed_count = 0
    sent = 0
    failed = 0
    unconfirmed = 0
    deadline = time.monotonic() + WORKER_RUNTIME_BUDGET_SECONDS

    # Claim only when enough time remains for SMTP and DB finalization.
    for _ in range(limit):
        remaining = deadline - time.monotonic()
        required_time = (
            settings.smtp_timeout_seconds + DB_FINALIZATION_RESERVE_SECONDS
        )
        if remaining < required_time:
            break

        claimed = claim_due_notifications(
'''

if source.count(old) != 1:
    raise SystemExit("Worker loop insertion point not found uniquely")

path.write_text(source.replace(old, new, 1))
print("WORKER_RUNTIME_BUDGET_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v
