# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 3: Rejecting Updates from Old Workers
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/notification_outbox.py")
s = p.read_text()

s = s.replace(
    "import sqlite3\n",
    "import sqlite3\nimport uuid\n",
    1,
)
s = s.replace(
    "    lease_until TEXT,\n",
    "    lease_until TEXT,\n    lease_token TEXT,\n",
    1,
)

s = s.replace(
    """        for event_id in ids:
            conn.execute(
                \"\"\"
                UPDATE notification_outbox
                SET status = 'sending',
                    attempts = attempts + 1,
                    lease_until = ?
                WHERE id = ?
                \"\"\",
                (lease_until, event_id),
            )
""",
    """        for event_id in ids:
            token = uuid.uuid4().hex
            conn.execute(
                \"\"\"
                UPDATE notification_outbox
                SET status = 'sending',
                    attempts = attempts + 1,
                    lease_until = ?,
                    lease_token = ?
                WHERE id = ?
                \"\"\",
                (lease_until, token, event_id),
            )
""",
    1,
)

s = s.replace(
    """def mark_notification_sent(
    db_path: Path,
    event_id: int,
    sent_at: str,
) -> bool:""",
    """def mark_notification_sent(
    db_path: Path,
    event_id: int,
    lease_token: str,
    sent_at: str,
) -> bool:""",
    1,
)
s = s.replace(
    """            SET status = 'sent', sent_at = ?, lease_until = NULL,
                last_error = NULL
            WHERE id = ? AND status = 'sending'
            \"\"\",
            (sent_at, event_id),""",
    """            SET status = 'sent', sent_at = ?, lease_until = NULL,
                lease_token = NULL, last_error = NULL
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            \"\"\",
            (sent_at, event_id, lease_token),""",
    1,
)

s = s.replace(
    """    event_id: int,
    error_code: str,
    now: str,""",
    """    event_id: int,
    lease_token: str,
    error_code: str,
    now: str,""",
    1,
)
s = s.replace(
    """            SELECT attempts FROM notification_outbox
            WHERE id = ? AND status = 'sending'
            \"\"\",
            (event_id,),""",
    """            SELECT attempts FROM notification_outbox
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            \"\"\",
            (event_id, lease_token),""",
    1,
)
s = s.replace(
    """            SET status = ?, available_at = ?, lease_until = NULL,
                last_error = ?
            WHERE id = ?
            \"\"\",
            (status, available_at, error_code[:128], event_id),""",
    """            SET status = ?, available_at = ?, lease_until = NULL,
                lease_token = NULL, last_error = ?
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            \"\"\",
            (status, available_at, error_code[:128], event_id, lease_token),""",
    1,
)

p.write_text(s)

p = Path("tests/test_notification_outbox.py")
s = p.read_text()
s = s.replace(
    """self.db_path, claimed[0]["id"], self.now
""",
    """self.db_path, claimed[0]["id"],
                claimed[0]["lease_token"], self.now
""",
    1,
)
s = s.replace(
    """self.db_path, first["id"], "network_error",
""",
    """self.db_path, first["id"], first["lease_token"], "network_error",
""",
    1,
)
s = s.replace(
    """self.db_path, second["id"], "network_error",
""",
    """self.db_path, second["id"], second["lease_token"], "network_error",
""",
    1,
)

insert = '''
    def test_stale_lease_owner_cannot_update_reclaimed_event(self):
        self.enqueue()
        first = claim_due_notifications(
            self.db_path, self.now, lease_seconds=10
        )[0]
        later = "2026-11-27T12:00:11+00:00"
        second = claim_due_notifications(self.db_path, later)[0]

        self.assertNotEqual(
            first["lease_token"], second["lease_token"]
        )
        self.assertFalse(
            mark_notification_sent(
                self.db_path, first["id"],
                first["lease_token"], later
            )
        )
        with self.assertRaises(ValueError):
            mark_notification_failed(
                self.db_path, first["id"], first["lease_token"],
                "stale_worker", later
            )
        self.assertTrue(
            mark_notification_sent(
                self.db_path, second["id"],
                second["lease_token"], later
            )
        )

'''
anchor = '    def test_expired_lease_can_be_reclaimed(self):\n'
if anchor not in s:
    raise SystemExit("Test insertion anchor not found")
s = s.replace(anchor, insert + anchor, 1)
p.write_text(s)
PY

echo "===== OUTBOX FENCING TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
