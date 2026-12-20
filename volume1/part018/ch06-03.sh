# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 6: Applying It to the Service
# Section: 6.2 Restarting
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 6 in this part

systemctl restart ai-defense-manager.service && systemctl status ai-defense-manager.service --no-pager -l
