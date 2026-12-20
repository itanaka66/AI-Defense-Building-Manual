# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 258 — Chapter 3: Restarting the API
# Run on: VM 230
# Script 1 of chapter 3 in this part

systemctl restart ai-defense-manager.service && printf '%s\n' '--- SERVICE STATE ---' && systemctl is-active ai-defense-manager.service && systemctl status ai-defense-manager.service --no-pager -l | head -25
