# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 81 — Chapter 2: Building the Recovery API
# Section: 2.3 Fixing the Test's Expected Value
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. INSPECT EXPECTED SCOPE SET ====="
sed -n '155,190p' tests/test_action_approval.py

echo
echo "===== 2. UPDATE TEST EXPECTATION ====="
python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_action_approval.py")
s = p.read_text()

old = '{"read", "analyze", "approve"}'
new = '{"read", "analyze", "approve", "recovery"}'

count = s.count(old)
if count != 1:
    print(f"SOURCE_MISMATCH: expected 1 occurrence, found {count}")
    raise SystemExit(1)

p.write_text(s.replace(old, new, 1))
print("TEST_EXPECTATION_UPDATED")
PY
if [ $? -ne 0 ]; then
    echo "SOURCE_EDIT_FAILED"
    exit 1
fi

echo
echo "===== 3. TARGETED APPROVAL SCOPE TEST ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
  tests.test_action_approval.TestActionApproval.test_approve_scope_is_registered -v
TARGET_RC=$?
echo "TARGET_EXIT=$TARGET_RC"

echo
echo "===== 4. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
FULL_RC=$?
echo "FULL_EXIT=$FULL_RC"

echo
echo "===== 5. RESULT ====="
echo "TARGET=$TARGET_RC FULL=$FULL_RC"
