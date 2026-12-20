# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 4: Analysis History
# Run on: VM 230
# Script 3 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create a staging analysis_history.py for production
# Changes: creates a temporary file in /var/tmp. Production itself and the DB unchanged

sed 's|^DB_PATH = Path("/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db")$|DB_PATH = Path("/opt/ai-defense-manager/data/ai-defense.db")|' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py > /var/tmp/analysis_history.production.py
