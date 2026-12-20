# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 5: The systemd Service
# Section: 5.2 Checks Before Starting
# Run on: security-core VM 220 (root)
# Script 6 of chapter 5 in this part

stat -c '%a %U:%G %n' \
  /opt/ai-defense-relay \
  /opt/ai-defense-relay/relay.py \
  /opt/ai-defense-relay/venv \
  /opt/ai-defense-relay/venv/bin/python
