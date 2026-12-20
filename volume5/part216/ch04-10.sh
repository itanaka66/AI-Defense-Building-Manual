# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 4: Handling Anomalies
# Run on: LXC401
# Script 10 of chapter 4 in this part

python3 -c 'import ast,pathlib,py_compile; p=pathlib.Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py"); ast.parse(p.read_text()); py_compile.compile(str(p),doraise=True); print("AST_PARSE_PASS"); print("PY_COMPILE_PASS"); print("LINES:",len(p.read_text().splitlines()))'
