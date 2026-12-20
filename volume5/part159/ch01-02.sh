# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 1: Preparing for Signing
# Section: 1.1 Checking the Key Pair
# Run on: LXC401
# Script 2 of chapter 1 in this part

stat -c '%F %a %U:%G %s bytes' /etc/firewall-executor/authorization-ed25519.pub && od -An -tx1 -N32 /etc/firewall-executor/authorization-ed25519.pub
