# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 3: Extending the Migration Tests
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify adding audit_logs.actor_principal_id is idempotent
# Changes: only the shadow's tests/test_execution_gateway.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py")
s = p.read_text()

old = '''            conn = sqlite3.connect(db_path)
            try:
                self.assertEqual(
                    conn.execute(
                        "SELECT COUNT(*) FROM audit_logs"
                    ).fetchone()[0],
                    1,
                )
                self.assertEqual(
                    conn.execute("PRAGMA integrity_check").fetchone()[0],
                    "ok",
                )
'''

new = '''            conn = sqlite3.connect(db_path)
            try:
                columns = {
                    row[1]
                    for row in conn.execute(
                        "PRAGMA table_info(audit_logs)"
                    ).fetchall()
                }
                self.assertIn("reason", columns)
                self.assertIn("actor_principal_id", columns)
                self.assertEqual(
                    conn.execute(
                        "SELECT COUNT(*) FROM audit_logs"
                    ).fetchone()[0],
                    1,
                )
                self.assertIsNone(
                    conn.execute(
                        "SELECT actor_principal_id FROM audit_logs"
                    ).fetchone()[0]
                )
                self.assertEqual(
                    conn.execute("PRAGMA integrity_check").fetchone()[0],
                    "ok",
                )
'''

if s.count(old) != 1:
    raise SystemExit(f"expected one idempotency block, found {s.count(old)}")

p.write_text(s.replace(old, new, 1))
print("Audit migration idempotency test updated")
PY
