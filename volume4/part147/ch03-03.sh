# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 3: Putting It into Production
# Section: 3.1 Production State and Saving the Original
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check that the production backup exists and its size
# Changes: none (read-only)
ls -lt /var/backups/ai-defense-manager/daily/analysis_history.py.pre-audit-principal-*
