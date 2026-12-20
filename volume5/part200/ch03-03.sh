# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 3: Adjusting the Tests
# Section: 3.1 Tests with a Real SQLite DB
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; import ast; p=Path("tests/test_firewall_authorization_transport_integration.py"); s=p.read_text(); old="    def response(self, **overrides):\n"; new="    def read_claims(self):\n        conn = sqlite3.connect(self.db_path)\n        conn.row_factory = sqlite3.Row\n        try:\n            return [dict(row) for row in conn.execute(\n                \"SELECT * FROM firewall_claim_outbox WHERE operation_id = ?\",\n                (OPERATION_ID,),\n            ).fetchall()]\n        finally:\n            conn.close()\n\n    def response(self, **overrides):\n"; assert s.count(old)==1, "Aborted: insertion point is not unique"; candidate=s.replace(old,new,1); ast.parse(candidate); p.write_text(candidate); print("READ_CLAIMS_HELPER_ADDED"); print("AST_PARSE_PASS")'
