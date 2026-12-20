# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 4: Analysis History
# Run on: VM 230
# Script 5 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: final check of the difference to apply to production
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/app/services/analysis_history.py /var/tmp/analysis_history.production.py
