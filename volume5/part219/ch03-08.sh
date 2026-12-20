# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 219 — Chapter 3: Checking Handles and References
# Run on: LXC401
# Script 8 of chapter 3 in this part

sha256sum /usr/local/libexec/firewall-executor-test/firewall_nftables.py /usr/local/libexec/firewall-executor-test/firewall_nftables.py.pre-handle-reference-validation-20261219 && python3 -c 'import ast,pathlib; p=pathlib.Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py"); ast.parse(p.read_text()); print("AST_PARSE_PASS"); print("LINES:",len(p.read_text().splitlines()))'
