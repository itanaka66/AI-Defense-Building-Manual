# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 2: Integration Tests
# Section: 2.1 Creating the Test File
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add authentication and principal validation tests to the shadow execution API
# Changes: shadow tests/test_execution_api.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat >> tests/test_execution_api.py <<'PY'

    def test_claim_persists_authenticated_identity(self):
        response = self.claim()
        self.assertEqual(response.status_code, 200, response.text)

        body = response.json()
        self.assertEqual(body["status"], "claimed")
        self.assertEqual(body["executor_id"], self.executor_token_id)

        row = self.db_execution(body["execution_id"])
        self.assertEqual(
            row,
            (
                self.executor_token_id,
                "executor-principal",
                "claimed",
            ),
        )

    def test_execute_scope_is_required(self):
        response = self.claim(self.read_token)
        self.assertEqual(response.status_code, 403, response.text)

    def test_authentication_is_required(self):
        response = self.claim(token=None)
        self.assertEqual(response.status_code, 401, response.text)
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_execution_api.py \
  && echo "AUTH_TESTS_COMPILE_OK"
