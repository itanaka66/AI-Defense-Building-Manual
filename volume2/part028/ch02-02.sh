# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 28 — Chapter 2: The Collector Had Stopped
# Section: 2.1 The Service State
# Run on: security-core VM 220 (root)
# Script 2 of chapter 2 in this part

systemctl list-units --type=service --all --no-legend | grep -i collector
