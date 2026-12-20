# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 3: The Test-Only Executor and DB
# Section: 3.1 Copying the Executor and DB Module
# Run on: LXC401
# Script 2 of chapter 3 in this part

printf '%s\n' '--- TEST COPY DIFF ---' && diff -u /usr/local/libexec/firewall-executor /usr/local/libexec/firewall-executor-test/firewall-executor-test | head -100; printf '%s\n' '--- TEST DB PATH ---'; grep -n '^DB_PATH' /usr/local/libexec/firewall-executor-test/firewall_authorization_db.py; printf '%s\n' '--- TEST SCRIPT IMPORTS ---'; grep -nE 'from firewall_authorization|from firewall_authorization_db|^NFT|^MAX_INPUT' /usr/local/libexec/firewall-executor-test/firewall-executor-test; printf '%s\n' '--- FILE OWNERSHIP / MODES ---'; stat -c '%U:%G %a %n' /usr/local/libexec/firewall-executor-test/* /var/lib/firewall-executor-test/data /var/lib/firewall-executor-test/.ssh; printf '%s\n' '--- PYTHON SYNTAX ---'; /usr/bin/python3 -c 'import ast,pathlib; p=pathlib.Path("/usr/local/libexec/firewall-executor-test"); files=sorted(p.glob("*.py"))+[p/"firewall-executor-test"]; [(ast.parse(f.read_text()),print("OK",f.name)) for f in files]'
