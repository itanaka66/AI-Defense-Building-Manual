# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 2: Integration Tests
# Section: 2.3 Error Cases
# Run on: VM 230
# Script 10 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: move the 3 error-case tests into the TestExecutionAPI class
# Changes: shadow tests/test_execution_api.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_api.py")
source = path.read_text()

marker = '\n\nif __name__ == "__main__":\n    unittest.main()\n'
if source.count(marker) != 1:
    raise SystemExit("MAIN_MARKER_NOT_UNIQUE")

before, after = source.split(marker, 1)

methods_marker = '\n    def test_claim_rejects_unapproved_proposal_with_409(self):'
if after.count(methods_marker) != 1:
    raise SystemExit("TEST_METHODS_NOT_FOUND")

methods = methods_marker + after.split(methods_marker, 1)[1]
if "self.assertEqual(count, 1)" not in methods:
    raise SystemExit("TEST_BLOCK_INCOMPLETE")

path.write_text(before + methods + marker)
print("ERROR_CASE_TESTS_MOVED_INTO_CLASS")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_execution_api.py \
  && echo "PY_COMPILE_OK"
