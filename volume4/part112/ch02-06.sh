# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 2: Integration Tests
# Section: 2.2 Fixing a Test Helper Function
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the helper misbehavior in the unauthenticated test
# Changes: shadow tests/test_execution_api.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_api.py")
source = path.read_text()

old = '''    def test_authentication_is_required(self):
        response = self.claim(token=None)
        self.assertEqual(response.status_code, 401, response.text)
'''

new = '''    def test_authentication_is_required(self):
        response = self.post(
            f"/api/v1/executions/proposals/{self.proposal_id}/claim"
        )
        self.assertEqual(response.status_code, 401, response.text)
'''

if source.count(old) != 1:
    raise SystemExit("EXPECTED_TEST_BLOCK_NOT_FOUND_OR_DUPLICATED")

path.write_text(source.replace(old, new, 1))
print("UNAUTHENTICATED_TEST_FIXED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_execution_api.py \
  && echo "PY_COMPILE_OK"
