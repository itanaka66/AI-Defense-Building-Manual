# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 4: The Relay Program
# Section: 4.2 Checking the Syntax
# Run on: security-core VM 220 (root)
# Script 3 of chapter 4 in this part

stat -c '%A %a %U:%G %s bytes' /opt/ai-defense-relay/relay.py && tail -n 25 /opt/ai-defense-relay/relay.py
