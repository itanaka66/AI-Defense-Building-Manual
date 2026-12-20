# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 2: Integration Tests
# Section: 2.1 Creating the Test File
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add ID spoofing rejection and cancellation tests to the shadow execution API
# Changes: shadow tests/test_execution_api.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat >> tests/test_execution_api.py <<'PY'

    def test_finish_rejects_client_supplied_identity_fields(self):
        claimed = self.claim()
        self.assertEqual(claimed.status_code, 200, claimed.text)
        execution_id = claimed.json()["execution_id"]

        started = self.post(
            f"/api/v1/executions/{execution_id}/start",
            self.executor_token,
        )
        self.assertEqual(started.status_code, 200, started.text)

        response = self.post(
            f"/api/v1/executions/{execution_id}/finish",
            self.executor_token,
            json={
                "succeeded": True,
                "executor_id": "forged-executor",
                "executor_principal_id": "forged-principal",
            },
        )
        self.assertEqual(response.status_code, 422, response.text)
        self.assertEqual(
            self.db_execution(execution_id)[2],
            "executing",
        )

    def test_cancel_and_confirm_cancel(self):
        claimed = self.claim()
        self.assertEqual(claimed.status_code, 200, claimed.text)
        execution_id = claimed.json()["execution_id"]

        started = self.post(
            f"/api/v1/executions/{execution_id}/start",
            self.executor_token,
        )
        self.assertEqual(started.status_code, 200, started.text)

        cancelled = self.post(
            f"/api/v1/executions/{execution_id}/cancel",
            self.executor_token,
        )
        self.assertEqual(cancelled.status_code, 200, cancelled.text)
        self.assertEqual(
            cancelled.json()["status"],
            "cancel_requested",
        )

        confirmed = self.post(
            f"/api/v1/executions/{execution_id}/confirm-cancel",
            self.executor_token,
        )
        self.assertEqual(confirmed.status_code, 200, confirmed.text)
        self.assertEqual(confirmed.json()["status"], "cancelled")


if __name__ == "__main__":
    unittest.main()
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_execution_api.py \
  && echo "FINAL_TESTS_COMPILE_OK"
