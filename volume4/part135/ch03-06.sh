# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 3: Extending the Migration Tests
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify actor_principal_id is also rolled back on failure
# Changes: only the shadow's tests/test_execution_gateway.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path
p = Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py")
s = p.read_text()
old = """                self.assertNotIn("reason", columns)

                rows = conn.execute("""
new = """                self.assertNotIn("reason", columns)
                self.assertNotIn("actor_principal_id", columns)

                rows = conn.execute("""
if s.count(old) != 1:
    raise SystemExit(f"expected one rollback assertion, found {s.count(old)}")
p.write_text(s.replace(old, new, 1))
print("Audit principal rollback assertion added")
'
