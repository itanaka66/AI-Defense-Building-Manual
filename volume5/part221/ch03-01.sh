# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 221 — Chapter 3: Fixing the Domain-Separation String
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c 'from pathlib import Path; p=Path("/usr/local/libexec/firewall-executor-test/firewall_inspect_signing.py"); s=p.read_text(); lines=s.splitlines(); i=next(i for i,x in enumerate(lines) if x.startswith("DOMAIN =")); old=lines[i]; assert old.count(chr(92)) == 2 and old.endswith("n\""); lines[i]="DOMAIN = b\"FW-INSPECT-EVIDENCE-V1"+chr(92)+"n\""; p.write_text("\n".join(lines)+"\n"); print("updated")'
