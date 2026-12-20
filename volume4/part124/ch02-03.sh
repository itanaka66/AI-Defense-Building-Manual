# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 124 — Chapter 2: The Notification Outbox
# Section: 2.2 Serializing the Check and the Update
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the check and update of mark_notification_failed atomically
# Changes: only the shadow's app/services/notification_outbox.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/notification_outbox.py")
source = path.read_text()

start = source.index("def mark_notification_failed(\n")
replacement_start = source.index(
    "    with _connect(Path(db_path)) as conn:\n",
    start,
)
end = source.index(
    "\n",
    source.index("        return status", replacement_start),
)

old = source[replacement_start:end]
expected = '''    with _connect(Path(db_path)) as conn:
        row = conn.execute(
            """
            SELECT attempts FROM notification_outbox
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            """,
            (event_id, lease_token),
        ).fetchone()
        if row is None:
            raise ValueError("Notification is not currently claimed")

        if row["attempts"] >= max_attempts:
            status = "dead_letter"
            available_at = now
        else:
            status = "pending"
            delay = base_delay_seconds * (2 ** (row["attempts"] - 1))
            available_at = (
                datetime.fromisoformat(now)
                + timedelta(seconds=delay)
            ).isoformat()

        conn.execute(
            """
            UPDATE notification_outbox
            SET status = ?, available_at = ?, lease_until = NULL,
                lease_token = NULL, last_error = ?
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            """,
            (status, available_at, error_code[:128], event_id, lease_token),
        )
        return status'''

if old != expected:
    raise SystemExit("Target function body differs; no changes made")

new = '''    with _connect(Path(db_path)) as conn:
        conn.execute("BEGIN IMMEDIATE")

        row = conn.execute(
            """
            SELECT attempts FROM notification_outbox
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            """,
            (event_id, lease_token),
        ).fetchone()
        if row is None:
            raise ValueError("Notification is not currently claimed")

        if row["attempts"] >= max_attempts:
            status = "dead_letter"
            available_at = now
        else:
            status = "pending"
            delay = base_delay_seconds * (2 ** (row["attempts"] - 1))
            available_at = (
                datetime.fromisoformat(now)
                + timedelta(seconds=delay)
            ).isoformat()

        cursor = conn.execute(
            """
            UPDATE notification_outbox
            SET status = ?, available_at = ?, lease_until = NULL,
                lease_token = NULL, last_error = ?
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            """,
            (status, available_at, error_code[:128], event_id, lease_token),
        )
        if cursor.rowcount != 1:
            raise ValueError("Notification lease changed during failure update")

        return status'''

path.write_text(source[:replacement_start] + new + source[end:])
print("NOTIFICATION_FAILURE_TRANSACTION_UPDATED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_notification_outbox -v
