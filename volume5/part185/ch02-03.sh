# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 185 — Chapter 2: A Temporary Verify-Only Operation
# Section: 2.2 Adding verify_only
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c '
import ast, difflib, hashlib, os, stat
from pathlib import Path
p = Path("/usr/local/libexec/firewall-executor")
b = Path("/usr/local/libexec/firewall-executor.pre-verify-only-20261213")
s = p.read_text()
old = b.read_text()
ast.parse(s)
print("syntax=PASS")
print("verify_only_occurrences=" + str(s.count("    elif action == \"verify_only\":")))
print("authorize_occurrences=" + str(s.count("    elif action == \"authorize\":")))
print("backup_unchanged=" + str(hashlib.sha256(b.read_bytes()).hexdigest() == "4478902647f74ab613cbb6b8e17dc2adb76e84c27367e8cf823f9aa1412f1860"))
st = p.stat()
print("mode=" + oct(stat.S_IMODE(st.st_mode)))
print("owner_uid=" + str(st.st_uid))
print("owner_gid=" + str(st.st_gid))
print("sha256=" + hashlib.sha256(p.read_bytes()).hexdigest())
print("".join(difflib.unified_diff(old.splitlines(True), s.splitlines(True), fromfile="backup", tofile="current")))
'
