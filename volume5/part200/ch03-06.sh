# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 3: Adjusting the Tests
# Section: 3.2 Reconciliation Tests
# Run on: VM 230
# Script 6 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; import ast; p=Path("tests/test_firewall_authorization_transport.py"); lines=p.read_text().splitlines(); target="        initialize_schema(self.conn)"; assert lines.count(target)==1, "Aborted: target line is not unique"; i=lines.index(target)+1; added=["        from app.services.firewall_claim_outbox import (","            initialize_schema as initialize_claim_schema,","        )","        initialize_claim_schema(self.conn)"]; candidate=lines[:i]+added+lines[i:]; source="\n".join(candidate)+"\n"; ast.parse(source); tmp=p.with_suffix(".py.candidate"); tmp.write_text(source); ast.parse(tmp.read_text()); tmp.replace(p); print("RECONCILE_CLAIM_SCHEMA_INIT_ADDED"); print("AST_PARSE_PASS")'
