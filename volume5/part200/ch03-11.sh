# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 3: Adjusting the Tests
# Section: 3.3 Rollback Test
# Run on: VM 230
# Script 11 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; import ast; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); old="        self.assertIsNone(row[\"registered_at\"])\n        self.assertFalse(failing_conn.in_transaction)\n"; new="        self.assertIsNone(row[\"registered_at\"])\n        claim_count = failing_conn.execute(\n            \"SELECT COUNT(*) FROM firewall_claim_outbox WHERE operation_id = ?\",\n            (OPERATION_ID,),\n        ).fetchone()[0]\n        self.assertEqual(claim_count, 0)\n        self.assertFalse(failing_conn.in_transaction)\n"; print("MATCH",s.count(old)); assert s.count(old)==1; updated=s.replace(old,new); ast.parse(updated); tmp=p.with_suffix(".py.candidate"); tmp.write_text(updated); ast.parse(tmp.read_text()); tmp.replace(p); print("ROLLBACK_CLAIM_ASSERTION_ADDED"); print("AST_PARSE_PASS")'
