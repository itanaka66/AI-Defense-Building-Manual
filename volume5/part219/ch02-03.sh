# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 219 — Chapter 2: Checking the Shape of Elements
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c 'import ast,pathlib; p=pathlib.Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py"); ast.parse(p.read_text()); print("AST_PARSE_PASS"); print("LINES:",len(p.read_text().splitlines()))' && diff -u /usr/local/libexec/firewall-executor-test/firewall_nftables.py.pre-element-validation-20261219 /usr/local/libexec/firewall-executor-test/firewall_nftables.py
