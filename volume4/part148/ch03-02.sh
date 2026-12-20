# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 3: Putting It into Production
# Section: 3.1 Saving the Original
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: verify the production backup before the change
# Changes: none (read-only)
stat -c '%n | %s bytes | %U:%G | %a' /var/backups/ai-defense-manager/daily/ai_analysis.py.pre-language-ja-20261201
