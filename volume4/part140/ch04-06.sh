# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 4: Analysis History
# Run on: VM 230
# Script 6 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the verified analysis_history.py for production
# Changes: replaces only production's analysis_history.py. DB and services unchanged

install -o root -g ai-defense -m 640 /var/tmp/analysis_history.production.py /opt/ai-defense-manager/app/services/analysis_history.py
