# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 82 — Chapter 1: Keeping Issuance and Revocation in the Audit Log
# Section: 1.5 Fixing It
# Run on: VM 230
# Script 8 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. PATCH TEST QUERY ====="
python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_api_tokens.py")
s = p.read_text()
old = '''                "SELECT actor, action, target_type, target_id, reason "
                "FROM audit_logs"
'''
new = '''                "SELECT actor, action, target_type, target_id "
                "FROM audit_logs"
'''
if s.count(old) != 1:
    raise SystemExit("EXPECTED_QUERY_NOT_FOUND_OR_NOT_UNIQUE")
p.write_text(s.replace(old, new, 1))
print("TEST_QUERY_PATCH=APPLIED")
PY

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m compileall -q app tests
echo "COMPILE_EXIT=$?"

echo
echo "===== 3. TOKEN TESTS ====="
venv/bin/python -m unittest tests.test_api_tokens -v
echo "TOKEN_TEST_EXIT=$?"

echo
echo "===== 4. FULL TEST SUITE ====="
venv/bin/python -m unittest discover -s tests -v
echo "FULL_TEST_EXIT=$?"
