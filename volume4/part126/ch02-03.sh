# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 126 — Chapter 2: Undoing Notification Claims
# Section: 2.2 Checking the Update Count
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the UPDATE count during claim
# Changes: only the shadow's app/services/notification_outbox.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path
import shutil

path = Path("app/services/notification_outbox.py")
source = path.read_text()

old = '''            conn.execute(
                """
                UPDATE notification_outbox
                SET status = 'sending',
                    attempts = attempts + 1,
                    lease_until = ?,
                    lease_token = ?
                WHERE id = ?
                """,
                (lease_until, token, event_id),
            )
'''

new = '''            cursor = conn.execute(
                """
                UPDATE notification_outbox
                SET status = 'sending',
                    attempts = attempts + 1,
                    lease_until = ?,
                    lease_token = ?
                WHERE id = ?
                """,
                (lease_until, token, event_id),
            )
            if cursor.rowcount != 1:
                raise RuntimeError(
                    "Notification claim did not update exactly one event"
                )
'''

if source.count(old) != 1:
    raise SystemExit("Target UPDATE not found uniquely. No changes made.")

backup = Path("/var/tmp/notification_outbox.py.before_claim_rowcount")
if backup.exists():
    raise SystemExit(f"Backup already exists: {backup}")

shutil.copy2(path, backup)
updated = source.replace(old, new, 1)
compile(updated, str(path), "exec")
path.write_text(updated)
compile(path.read_text(), str(path), "exec")

print("CLAIM_ROWCOUNT_CHECK_ADDED")
print(f"Backup: {backup}")
PY
