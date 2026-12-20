# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 175 — Chapter 1: Writing the Lifecycle Tests First
# Section: 1.2 Writing the Tests
# Run on: LXC401
# Script 3 of chapter 1 in this part

python3 -c 'from pathlib import Path; p=Path("/root/firewall-authorization-tests/test_lifecycle.py"); lines=p.read_text().splitlines(); lines[10]="        self.conn.execute("+chr(39)+"CREATE TABLE operations (operation_id TEXT PRIMARY KEY, status TEXT NOT NULL CHECK(status IN ("+chr(34)+"authorized"+chr(34)+","+chr(34)+"active"+chr(34)+","+chr(34)+"expired"+chr(34)+","+chr(34)+"failed"+chr(34)+","+chr(34)+"recovery_required"+chr(34)+","+chr(34)+"revoked"+chr(34)+")), expires_at INTEGER NOT NULL)"+chr(39)+")"; p.write_text("\n".join(lines)+"\n"); print("FIXED",p,"line",11)'
