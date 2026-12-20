# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 208 — Chapter 2: Checking with Real Signatures
# Section: 2.1 Correspondence Between the Signing Key and the Verification Public Key
# Run on: LXC401
# Script 1 of chapter 2 in this part

sudo stat -c '%U:%G %a %s bytes %n' /etc/firewall-executor/authorization-ed25519.pub && sudo file /etc/firewall-executor/authorization-ed25519.pub && sudo od -An -tx1 -N8 /etc/firewall-executor/authorization-ed25519.pub
