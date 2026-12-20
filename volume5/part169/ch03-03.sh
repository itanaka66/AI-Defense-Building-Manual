# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 169 — Chapter 3: Adding lookup to the Executor
# Section: 3.3 File Permissions
# Run on: LXC401
# Script 3 of chapter 3 in this part

stat -c '%n owner=%U:%G mode=%a size=%s' /usr/local/libexec/firewall-executor /usr/local/libexec/firewall_authorization_db.py && sha256sum /usr/local/libexec/firewall-executor.pre-lookup-20261212 /usr/local/libexec/firewall_authorization_db.py.pre-lookup-20261212
