# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 4: Checking with the Production Key Pair
# Run on: LXC401
# Script 2 of chapter 4 in this part

stat -c '%U:%G %a %s %n' /etc/firewall-executor/inspect-ed25519.pem /etc/firewall-executor/inspect-ed25519.pub /usr/local/libexec/firewall_inspect_signing.py
