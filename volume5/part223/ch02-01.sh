# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 2: Checking with a Copy of the Production Executor
# Section: 2.1 Backup and Copy
# Run on: LXC401
# Script 1 of chapter 2 in this part

cp -a /usr/local/libexec/firewall-executor /var/backups/firewall-executor.pre-inspect-signing-20261219 && sha256sum /usr/local/libexec/firewall-executor /var/backups/firewall-executor.pre-inspect-signing-20261219
