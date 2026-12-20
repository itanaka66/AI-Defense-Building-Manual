# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 2: The systemd Service
# Section: 2.3 Starting
# Run on: VM 230
# Script 6 of chapter 2 in this part

systemctl start ai-defense-manager.service && systemctl status ai-defense-manager.service --no-pager -l
