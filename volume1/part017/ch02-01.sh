# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 2: The systemd Service
# Section: 2.1 The Unit File
# Run on: VM 230
# Script 1 of chapter 2 in this part

systemctl list-unit-files --type=service | grep -E 'ai-defense-manager|ai-defense' || true
