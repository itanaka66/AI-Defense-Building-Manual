# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 105 — Chapter 2: Judging Independence by Principal ID
# Section: 2.2 Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_verification_service.py only
# Purpose: reflect the independence judgment by principal_id in the tests
# Changes: 1 shadow test file. A backup is created before changes. No production changes

set -e
cd /var/tmp/ai-defense-manager-shadow

FILE="tests/test_execution_verification_service.py"
cp -a "$FILE" "$FILE.bak-principal-independence"

 /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_verification_service.py")
source = path.read_text()

old_default = '''            "verifier_id": "independent-verifier",
            "result": "verified",'''
new_default = '''            "verifier_id": "independent-verifier",
            "verifier_principal_id": "independent-principal",
            "result": "verified",'''

old_test = '''    def test_executor_cannot_verify_own_execution(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(verifier_id="executor-1")
'''
new_test = '''    def test_executor_cannot_verify_own_execution(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(verifier_principal_id="executor-1")
'''

if source.count(old_default) != 1:
    raise SystemExit("DEFAULT_MATCH_COUNT_INVALID")
if source.count(old_test) != 1:
    raise SystemExit("TEST_MATCH_COUNT_INVALID")

source = source.replace(old_default, new_default)
source = source.replace(old_test, new_test)
path.write_text(source)
print("VERIFICATION_TEST_IDENTITY_UPDATED")
PY

echo "===== TARGETED VERIFICATION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_service -v
