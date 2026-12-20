# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 5: The systemd Service
# Section: 5.1 The Unit File
# Run on: security-core VM 220 (root)
# Script 1 of chapter 5 in this part

test ! -e /etc/systemd/system/ai-defense-relay.service && echo "SERVICE_UNIT_NAME_AVAILABLE" || echo "SERVICE_UNIT_ALREADY_EXISTS"
