# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 6: Replacing inspect
# Run on: LXC401
# Script 3 of chapter 6 in this part

python3 -c 'import ast,pathlib,subprocess; p=pathlib.Path("/usr/local/libexec/firewall-executor-test/firewall-executor-test"); s=p.read_text(); ast.parse(s); compile(s,str(p),"exec"); print("AST_PARSE_PASS"); print("COMPILE_PASS"); subprocess.run(["diff","-u",str(p)+".pre-cli-snapshot-20261219",str(p)],check=False)'
