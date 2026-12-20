# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 2: Adding the Functions
# Section: 2.5 Judging Together
# Run on: LXC401
# Script 6 of chapter 2 in this part

python3 -c 'import ast,pathlib; p=pathlib.Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py"); ast.parse(p.read_text()); print("AST_PARSE_PASS"); print("LINES:",len(p.read_text().splitlines()))'
