# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 3: Putting It into Production
# Section: 3.1 Saving the Original
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: back up the production AI analysis service before the change
# Changes: creates 1 backup file
cp -a /opt/ai-defense-manager/app/services/ai_analysis.py /var/backups/ai-defense-manager/daily/ai_analysis.py.pre-language-ja-20261201
