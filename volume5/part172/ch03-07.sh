# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 3: When Sending and Reconciliation Overlap
# Section: 3.4 Adding a Recovery Test
# Run on: VM 230
# Script 7 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python -c '
from pathlib import Path
p=Path("tests/test_firewall_authorization_transport.py")
s=p.read_text()
anchor="""        self.assertEqual(reconcile_result, {
            "selected": 1, "registered": 1, "unknown": 0, "failed": 0,
        })
"""
replacement="""        print("DIAG_COMMIT_COUNT", FailingSecondCommitConnection.commit_count)
        print("DIAG_LOOKUP_CALL_COUNT", lookups.call_count)
        print("DIAG_SEND_CALL_COUNT", sends.call_count)
        print("DIAG_ROW_AFTER_RECONCILE", dict(row_after_reconcile))
        self.assertEqual(reconcile_result, {
            "selected": 1, "registered": 1, "unknown": 0, "failed": 0,
        })
"""
if s.count(anchor)!=1:
    raise SystemExit("DIAGNOSTIC_ANCHOR_NOT_UNIQUE; file unchanged")
p.write_text(s.replace(anchor,replacement,1))
print("DIAGNOSTICS_ADDED")
'
