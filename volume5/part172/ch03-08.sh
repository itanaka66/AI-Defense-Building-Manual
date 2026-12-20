# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 3: When Sending and Reconciliation Overlap
# Section: 3.4 Adding a Recovery Test
# Run on: VM 230
# Script 8 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python -c '
from pathlib import Path
p=Path("tests/test_firewall_authorization_transport.py")
s=p.read_text()
old="sends = MagicMock(return_value=valid_response())"
new="sends = MagicMock(return_value=valid_response().decode(\"utf-8\"))"
if s.count(old)!=1:
    raise SystemExit("SEND_FIX_ANCHOR_NOT_UNIQUE")
s=s.replace(old,new,1)
for line in (
    "        print(\"DIAG_COMMIT_COUNT\", FailingSecondCommitConnection.commit_count)\n",
    "        print(\"DIAG_LOOKUP_CALL_COUNT\", lookups.call_count)\n",
    "        print(\"DIAG_SEND_CALL_COUNT\", sends.call_count)\n",
    "        print(\"DIAG_ROW_AFTER_RECONCILE\", dict(row_after_reconcile))\n",
):
    if s.count(line)!=1:
        raise SystemExit("DIAGNOSTIC_ANCHOR_NOT_UNIQUE: "+line.strip())
    s=s.replace(line,"",1)
p.write_text(s)
print("TEST_FIX_APPLIED")
'
