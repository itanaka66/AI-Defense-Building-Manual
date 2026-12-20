# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 1: Why the Analysis Fails
# Section: 1.2 Log and Connection Target
# Run on: ai-defense-manager VM 230 (root)
# Script 4 of chapter 1 in this part

journalctl -u ai-defense-manager.service --since "5 minutes ago" --no-pager -n 100
