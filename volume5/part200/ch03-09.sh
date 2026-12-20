# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 3: Adjusting the Tests
# Section: 3.2 Reconciliation Tests
# Run on: VM 230
# Script 9 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; import ast; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); old="        self, mocked_time, connection, mark, enqueue, get_unknown, lookup, send\n"; new="        self, mocked_time, connection, enqueue, mark, get_unknown, lookup, send\n"; print("MATCH",s.count(old)); assert s.count(old)==1; updated=s.replace(old,new); ast.parse(updated); tmp=p.with_suffix(".py.candidate"); tmp.write_text(updated); ast.parse(tmp.read_text()); tmp.replace(p); print("MOCK_ARGUMENT_ORDER_FIXED"); print("AST_PARSE_PASS")'
