# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 1: Checking the Current Application
# Section: 1.3 Is It Running?
# Run on: ai-defense-manager VM 230 (root)
# Script 9 of chapter 1 in this part

systemctl list-units --type=service --all | grep -iE 'ai-defense|uvicorn'
