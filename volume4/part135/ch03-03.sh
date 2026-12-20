# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 3: Extending the Migration Tests
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify old audit_logs rows are kept and actor_principal_id starts as NULL
# Changes: only the shadow's tests/test_execution_gateway.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py")
s = p.read_text()

old = '''                self.assertIn("reason", columns)

                rows = conn.execute(
                    """
                    SELECT audit_id, occurred_at, actor, action,
                           target_type, target_id, reason
                    FROM audit_logs
                    '''
new = '''                self.assertIn("reason", columns)
                self.assertIn("actor_principal_id", columns)

                rows = conn.execute(
                    """
                    SELECT audit_id, occurred_at, actor, action,
                           target_type, target_id, reason,
                           actor_principal_id
                    FROM audit_logs
                    '''

if s.count(old) != 1:
    raise SystemExit(f"expected one test block, found {s.count(old)}")

s = s.replace(old, new, 1)

old = '''                self.assertIsNone(rows[0]["reason"])
            finally:
'''
new = '''                self.assertIsNone(rows[0]["reason"])
                self.assertIsNone(rows[0]["actor_principal_id"])
            finally:
'''

if s.count(old) != 1:
    raise SystemExit(f"expected one legacy-row assertion, found {s.count(old)}")

s = s.replace(old, new, 1)
p.write_text(s)
print("Legacy audit preservation test updated")
PY
