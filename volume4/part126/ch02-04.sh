# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 126 — Chapter 2: Undoing Notification Claims
# Section: 2.2 Checking the Update Count
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a test for detecting rowcount=0 and rolling back everything
# Changes: only 1 shadow test file

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path
import shutil

path = Path("tests/test_notification_outbox.py")
source = path.read_text()

needle = '''    def test_claim_reclaims_expired_lease_with_new_token(self):
'''

addition = '''    def test_claim_rolls_back_when_update_rowcount_is_zero(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "outbox.db"
            now = "2026-11-29T12:00:00+00:00"
            self._create_event(db_path, attempts=0)
            self._create_event(db_path, attempts=1)

            conn = sqlite3.connect(str(db_path))
            try:
                conn.execute(
                    """
                    CREATE TRIGGER ignore_second_claim
                    BEFORE UPDATE ON notification_outbox
                    WHEN OLD.id = 2
                    BEGIN
                        SELECT RAISE(IGNORE);
                    END
                    """
                )
                conn.commit()
            finally:
                conn.close()

            with self.assertRaisesRegex(
                RuntimeError,
                "did not update exactly one event",
            ):
                notification_outbox.claim_due_notifications(
                    db_path, now, limit=2, lease_seconds=60
                )

            conn = sqlite3.connect(str(db_path))
            try:
                rows = conn.execute(
                    """
                    SELECT status, attempts, lease_token, lease_until
                    FROM notification_outbox
                    ORDER BY id
                    """
                ).fetchall()
            finally:
                conn.close()

            self.assertEqual(
                rows,
                [
                    ("pending", 0, None, None),
                    ("pending", 1, None, None),
                ],
            )

'''

if source.count(needle) != 1:
    raise SystemExit("Insertion point is not unique. No changes made.")

backup = Path("/var/tmp/test_notification_outbox.py.before_claim_rowcount_test")
if backup.exists():
    raise SystemExit(f"Backup already exists: {backup}")

updated = source.replace(needle, addition + needle, 1)
compile(updated, str(path), "exec")
shutil.copy2(path, backup)
path.write_text(updated)
compile(path.read_text(), str(path), "exec")

print("CLAIM_ROWCOUNT_TEST_ADDED")
print(f"Backup: {backup}")
PY
