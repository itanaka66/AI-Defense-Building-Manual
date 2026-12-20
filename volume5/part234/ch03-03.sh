# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 234 — Chapter 3: Stopping Sending Safely
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_firewall_claim_transport_cli.py")
source = path.read_text()
old = '''    def test_reconciliation_exception_still_runs_sender(self):
        code, result, order = self.run_cli(reconcile_error=True)
        self.assertEqual(code, 2)
        self.assertEqual(order, ["reconcile", "send"])
        self.assertEqual(result["status"], "partial_failure")
        self.assertEqual(result["reconciliation"]["status"], "worker_error")
'''
new = '''    def test_reconciliation_exception_skips_sender(self):
        code, result, order = self.run_cli(reconcile_error=True)
        self.assertEqual(code, 2)
        self.assertEqual(order, ["reconcile"])
        self.assertEqual(result["status"], "partial_failure")
        self.assertEqual(result["reconciliation"]["status"], "worker_error")
        self.assertEqual(result["sending"]["status"], "skipped_reconciliation_error")
'''
if source.count(old) != 1:
    raise SystemExit("Expected reconciliation exception test not found exactly once; no changes made")
path.write_text(source.replace(old, new))
print("CLAIM_TRANSPORT_FAIL_CLOSED_TEST_UPDATED")
PY
