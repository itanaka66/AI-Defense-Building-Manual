# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 2: Building Approve and Reject
# Section: 2.3 Fixing the Test
# Run on: VM 230
# Script 2 of chapter 2 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== FIX TEST CONNECTION TRANSACTION HANDLING ====="
python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_action_approval.py")
s = p.read_text()

old = """        @contextmanager
        def fake_connection():
            yield self.conn
"""
new = """        @contextmanager
        def fake_connection():
            with self.conn:
                yield self.conn
"""

if old not in s:
    raise SystemExit("Expected test connection block not found; no change made")

p.write_text(s.replace(old, new, 1))
print("TEST_CONNECTION_FIX_APPLIED")
PY

echo
echo "===== TARGETED APPROVAL TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_action_approval.py' -v

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v

echo
echo "===== APPROVAL IMPLEMENTATION FILES ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/action_approval.py \
  app/api/approvals.py \
  tests/test_action_approval.py \
  app/services/api_tokens.py \
  app/main.py

echo
echo "===== ROUTER AND SCOPE ====="
grep -n 'ALLOWED_SCOPES' app/services/api_tokens.py
grep -n -E 'approvals_router|include_router' app/main.py

echo
echo "===== SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts
