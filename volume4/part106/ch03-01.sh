# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 3: Checking the Principal ID at claim, start and finish
# Section: 3.1 A Function to Check Principal IDs
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow execution gateway and dedicated tests
# Purpose: fix the validation rules for an authenticated executor principal in tests
# Changes: shadow test file only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

cat > /var/tmp/add_executor_principal_test.py <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
text = path.read_text()

if "test_authenticated_executor_principal_validation" in text:
    raise SystemExit("TEST_ALREADY_EXISTS")

anchor = "\n\nif __name__ == \"__main__\":\n"

addition = '''

class TestAuthenticatedExecutorPrincipal(unittest.TestCase):
    def test_authenticated_executor_principal_validation(self):
        from app.services.execution_gateway import (
            _validate_executor_principal,
            ExecutionIntegrityError,
        )

        self.assertEqual(
            _validate_executor_principal("principal-123"),
            "principal-123",
        )

        for invalid in (None, "", " principal", "principal ", "x" * 129):
            with self.subTest(value=invalid):
                with self.assertRaises((ValueError, ExecutionIntegrityError)):
                    _validate_executor_principal(invalid)

'''

if text.count(anchor) != 1:
    raise SystemExit("TEST_INSERTION_ANCHOR_NOT_UNIQUE")

path.write_text(text.replace(anchor, addition + anchor, 1))
print("AUTHENTICATED_EXECUTOR_PRINCIPAL_TEST_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python /var/tmp/add_executor_principal_test.py
