# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 171 — Chapter 3: Tests for Reconciliation Failures
# Section: 3.2 Commit Failure
# Run on: VM 230
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager && ./.test-venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); old="        failing_conn = sqlite3.connect(\n            \":memory:\", factory=FailingCommitConnection\n        )\n        self.conn.backup(failing_conn)"; new="        failing_conn = sqlite3.connect(\n            \":memory:\", factory=FailingCommitConnection\n        )\n        failing_conn.row_factory = sqlite3.Row\n        self.conn.backup(failing_conn)"; assert s.count(old)==1; p.write_text(s.replace(old,new,1)); print("UPDATED: failing connection row_factory")'
