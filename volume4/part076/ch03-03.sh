# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 3: Approval Tests over HTTP
# Section: 3.2 Fixing the Test
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. FIX HTTP TEST AUTH HEADER DEFAULT ====="
python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_action_approval.py")
source = path.read_text()

old = '''    def post(self, operation="approve", authorization=None):
        headers = {}
        if authorization is not None:
            headers["Authorization"] = authorization
        return self.client.post(
'''

new = '''    def post(self, operation="approve", authorization=None, include_auth=True):
        headers = {}
        if include_auth:
            headers["Authorization"] = authorization or self.authorization
        return self.client.post(
'''

if source.count(old) != 1:
    raise SystemExit("Expected post() helper not found exactly once")

source = source.replace(old, new)

old_no_auth = '''    def test_approval_route_requires_authentication(self):
        response = self.post()
'''
new_no_auth = '''    def test_approval_route_requires_authentication(self):
        response = self.post(include_auth=False)
'''

if source.count(old_no_auth) != 1:
    raise SystemExit("Expected unauthenticated test not found exactly once")

source = source.replace(old_no_auth, new_no_auth)
path.write_text(source)
print("HTTP_TEST_AUTH_HEADER_FIX_APPLIED")
PY

echo
echo "===== 2. TARGETED APPROVAL TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_action_approval.py' -v
TARGETED_EXIT=$?
echo "TARGETED_TEST_EXIT=$TARGETED_EXIT"

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v
FULL_EXIT=$?
echo "FULL_TEST_EXIT=$FULL_EXIT"

echo
echo "===== 4. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' tests/test_action_approval.py
sha256sum tests/test_action_approval.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts

test "$TARGETED_EXIT" -eq 0 && test "$FULL_EXIT" -eq 0
