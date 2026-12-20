# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 219 — Chapter 3: Checking Handles and References
# Run on: LXC401
# Script 4 of chapter 3 in this part

python3 -c 'import ast,pathlib,difflib; p=pathlib.Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py"); b=pathlib.Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py.pre-handle-reference-validation-20261219"); s=p.read_text(); old=b.read_text(); ast.parse(s); print("AST_PARSE_PASS"); print("LINES:",len(s.splitlines())); print("DIFF_LINES:",sum(1 for x in difflib.unified_diff(old.splitlines(),s.splitlines()))); print("".join(difflib.unified_diff(old.splitlines(True),s.splitlines(True),fromfile="backup",tofile="current")))'
