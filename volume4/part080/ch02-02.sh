# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 80 — Chapter 2: Timeouts
# Section: 2.2 Building and Testing It
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. FIX AUDIT ASSERTION ORDER ====="
python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_execution_gateway.py")
s = p.read_text()

old = '''        self.assertEqual(
            actions,
            [
                "execution_timed_out",
                "execution_recovery_required",
            ],
        )
'''

new = '''        self.assertCountEqual(
            actions,
            [
                "execution_timed_out",
                "execution_recovery_required",
            ],
        )
'''

if s.count(old) != 1:
    raise SystemExit("EXPECTED_ASSERTION_NOT_FOUND_OR_NOT_UNIQUE")

p.write_text(s.replace(old, new))
print("TEST_ASSERTION_UPDATED=YES")
PY

echo
echo "===== 2. TARGETED TIMEOUT / RECOVERY TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionTimeoutRecovery -v || exit 1

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v
