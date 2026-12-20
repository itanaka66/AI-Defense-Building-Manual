# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 192 — Chapter 5: Checking the Scope of the Change
# Run on: LXC401
# Script 1 of chapter 5 in this part

python3 -c '
import ast,hashlib
from pathlib import Path
p=Path("/usr/local/libexec/firewall-executor")
b=Path("/usr/local/libexec/firewall-executor.pre-candidate-structural-20261215")
src=p.read_text()
ast.parse(src,filename=str(p))
print("current_sha256="+hashlib.sha256(p.read_bytes()).hexdigest())
print("backup_sha256="+hashlib.sha256(b.read_bytes()).hexdigest())
print("backup_matches_recorded="+str(hashlib.sha256(b.read_bytes()).hexdigest()=="07e635ea305635a98d92706c4a52f4f67700518eba83fb8b5777be9905fa6a49"))
print("syntax=PASS")
print("current_size="+str(len(src)))
print("backup_exists="+str(b.is_file()))
'
