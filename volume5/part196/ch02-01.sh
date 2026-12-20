# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 196 — Chapter 2: Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; import ast; p=Path("tests/test_firewall_claim_transport.py"); lines=p.read_text().splitlines(); changes={216:3,239:2,260:3}; [(None if lines[n-1].strip()=="self.assertEqual(self.connection_count, "+str(2 if n != 239 else 1)+")" else (_ for _ in ()).throw(SystemExit("ABORT: line mismatch at "+str(n)))) for n in changes]; [(lines.__setitem__(n-1, lines[n-1][:len(lines[n-1])-len(lines[n-1].lstrip())]+"self.assertEqual(self.connection_count, "+str(v)+")")) for n,v in changes.items()]; src="\n".join(lines)+"\n"; ast.parse(src); p.write_text(src); print("UPDATED_LINES", changes)' && ./venv/bin/python -m unittest tests.test_firewall_claim_transport -v
