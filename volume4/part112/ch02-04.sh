# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 2: Integration Tests
# Section: 2.1 Creating the Test File
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add principal mismatch and state transition tests to the shadow execution API
# Changes: shadow tests/test_execution_api.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat >> tests/test_execution_api.py <<'PY'

    def test_different_principal_cannot_start_execution(self):
        claimed = self.claim()
        self.assertEqual(claimed.status_code, 200, claimed.text)
        execution_id = claimed.json()["execution_id"]

        response = self.post(
            f"/api/v1/executions/{execution_id}/start",
            self.other_token,
        )
        self.assertEqual(response.status_code, 403, response.text)
        self.assertEqual(
            self.db_execution(execution_id)[2],
            "claimed",
        )

    def test_claim_start_and_finish_state_transitions(self):
        claimed = self.claim()
        self.assertEqual(claimed.status_code, 200, claimed.text)
        execution_id = claimed.json()["execution_id"]

        started = self.post(
            f"/api/v1/executions/{execution_id}/start",
            self.executor_token,
        )
        self.assertEqual(started.status_code, 200, started.text)
        self.assertEqual(started.json()["status"], "executing")

        finished = self.post(
            f"/api/v1/executions/{execution_id}/finish",
            self.executor_token,
            json={"succeeded": True},
        )
        self.assertEqual(finished.status_code, 200, finished.text)
        self.assertEqual(finished.json()["status"], "succeeded")

        self.assertEqual(
            self.db_execution(execution_id)[2],
            "succeeded",
        )
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_execution_api.py \
  && echo "STATE_TESTS_COMPILE_OK"
