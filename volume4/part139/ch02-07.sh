# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 2: Checking What to Watch for in Production
# Section: 2.3 Production DB Backups
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the latest state of production DB backups
# Changes: none (read-only)

ls -lht /var/backups/ai-defense-manager/daily/
