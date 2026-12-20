# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 5: The systemd Service
# Section: 5.2 Checks Before Starting
# Run on: security-core VM 220 (root)
# Script 12 of chapter 5 in this part

grep -nA12 -B3 'def log_message' /opt/ai-defense-relay/relay.py
