# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 3: Adjusting the Tests
# Section: 3.1 Tests with a Real SQLite DB
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; import ast; p=Path("tests/test_firewall_authorization_transport_integration.py"); lines=p.read_text().splitlines(); target="        self.assertIsNotNone(record[\"response_json\"])"; assert lines.count(target)==1, "Aborted: target line is not unique"; i=lines.index(target)+1; added=["        claims = self.read_claims()","        self.assertEqual(len(claims), 1)","        self.assertEqual(claims[0][\"operation_id\"], OPERATION_ID)","        self.assertEqual(claims[0][\"request_digest\"], DIGEST)","        self.assertEqual(claims[0][\"status\"], \"pending\")","        self.assertEqual(str(__import__(\"uuid\").UUID(claims[0][\"claim_id\"])), claims[0][\"claim_id\"])","        self.assertIsNotNone(claims[0][\"created_at\"])"]; candidate=lines[:i]+added+lines[i:]; source="\n".join(candidate)+"\n"; ast.parse(source); tmp=p.with_suffix(".py.candidate"); tmp.write_text(source); ast.parse(tmp.read_text()); tmp.replace(p); print("SUCCESS_CLAIM_ASSERTIONS_ADDED"); print("AST_PARSE_PASS")'
