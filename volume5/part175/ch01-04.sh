# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 175 — Chapter 1: Writing the Lifecycle Tests First
# Section: 1.2 Writing the Tests
# Run on: LXC401
# Script 4 of chapter 1 in this part

python3 -c 'from pathlib import Path; p=Path("/root/firewall-authorization-tests/test_lifecycle.py"); lines=p.read_text().splitlines(); fixes={42:"        self.assertEqual(self.conn.execute(\"SELECT status FROM operations WHERE operation_id=\x27old\x27\").fetchone()[0],\"expired\")",47:"        self.assertEqual(self.conn.execute(\"SELECT status FROM operations WHERE operation_id=\x27valid\x27\").fetchone()[0],\"authorized\")",51:"        self.assertEqual(self.conn.execute(\"SELECT status FROM operations WHERE operation_id=\x27active\x27\").fetchone()[0],\"active\")",56:"        self.assertEqual(self.conn.execute(\"SELECT status FROM operations WHERE operation_id=\x27old\x27\").fetchone()[0],\"authorized\")"}; [lines.__setitem__(n-1,v) for n,v in fixes.items()]; p.write_text("\n".join(lines)+"\n"); print("FIXED_LINES",",".join(map(str,fixes)))'
