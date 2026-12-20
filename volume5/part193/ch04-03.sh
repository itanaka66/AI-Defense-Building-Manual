# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 193 — Chapter 4: Testing with the Whole Executor
# Section: 4.3 Syntax and Permissions
# Run on: LXC401
# Script 3 of chapter 4 in this part

python3 -c '
from pathlib import Path
import hashlib,stat
for name in ("firewall-executor","firewall_authorization_db.py"):
 p=Path("/usr/local/libexec")/name
 compile(p.read_text(),str(p),"exec")
 s=p.stat()
 print(name,"syntax=PASS","owner_uid="+str(s.st_uid),"mode="+oct(stat.S_IMODE(s.st_mode)),"sha256="+hashlib.sha256(p.read_bytes()).hexdigest())
e=Path("/usr/local/libexec/firewall-executor").read_text()
assert e.count("elif action == \"claim\":")==1
branch=e.split("elif action == \"claim\":",1)[1].split("elif action == \"inspect\":",1)[0]
assert "lease_seconds=30" in branch
assert "firewall_mutated\": False" in branch
assert "subprocess.run" not in branch
print("claim_branch_static_checks=PASS")
'
