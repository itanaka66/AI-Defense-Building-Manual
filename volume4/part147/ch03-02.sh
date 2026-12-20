# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 3: Putting It into Production
# Section: 3.1 Production State and Saving the Original
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: back up the production file to be fixed
# Changes: creates a new backup file only
cp -a /opt/ai-defense-manager/app/services/analysis_history.py /var/backups/ai-defense-manager/daily/analysis_history.py.pre-audit-principal-$(date +%Y%m%dT%H%M%S)
