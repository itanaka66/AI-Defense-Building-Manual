# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 234 — Chapter 3: Stopping Sending Safely
# Run on: VM 230
# Script 7 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_firewall_claim_transport_cli.py")
source = path.read_text()
anchor = '''    def test_sending_exception_returns_failure(self):
'''
addition = '''    def test_reconciliation_worker_error_result_skips_sender(self):
        code, result, order = self.run_cli(
            reconciliation={"status": "worker_error"}
        )
        self.assertEqual(code, 2)
        self.assertEqual(order, ["reconcile"])
        self.assertEqual(result["status"], "partial_failure")
        self.assertEqual(result["sending"]["status"], "skipped_reconciliation_error")

'''
if source.count(anchor) != 1:
    raise SystemExit("Expected test insertion point not found exactly once; no changes made")
path.write_text(source.replace(anchor, addition + anchor))
print("CLAIM_TRANSPORT_WORKER_ERROR_RESULT_TEST_ADDED")
PY
