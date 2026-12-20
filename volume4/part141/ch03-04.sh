# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 3: The Analysis API
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference of the analysis API from production
# Changes: none

diff -u /opt/ai-defense-manager/app/api/analysis.py /var/tmp/analysis.production.py
