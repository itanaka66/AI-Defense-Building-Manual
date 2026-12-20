# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 175 — Chapter 3: Adding expire to the Executor
# Section: 3.1 Adding the Operation
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 -m py_compile /usr/local/libexec/firewall-executor /usr/local/libexec/firewall_authorization_db.py && printf '%s\n' '=== DIFF ===' && diff -u /usr/local/libexec/firewall-executor.pre-expire-action /usr/local/libexec/firewall-executor && printf '%s\n' '=== MODES ===' && stat -c '%a %U:%G %n' /usr/local/libexec/firewall-executor /usr/local/libexec/firewall-executor.pre-expire-action /usr/local/libexec/firewall_authorization_db.py
