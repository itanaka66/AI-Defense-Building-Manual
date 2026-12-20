# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 229 — Chapter 3: Fixing the Tests
# Section: 3.2 The Different Public Key Test
# Run on: VM 230
# Script 11 of chapter 3 in this part

python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); lines=p.read_text().splitlines(); i=397; old=lines[i]; assert "b" + chr(34) + chr(92)*2 + "n" + chr(34) in old, repr(old); lines[i]=old.replace(chr(92)*2+"n", chr(92)+"n"); p.write_text("\n".join(lines)+"\n"); print("line 398 corrected:", repr(lines[i]))'
