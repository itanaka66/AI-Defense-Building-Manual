# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 3: The Analysis API
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check principal_id support in the analysis API
# Changes: none

diff -u /opt/ai-defense-manager/app/api/analysis.py /var/tmp/ai-defense-manager-shadow/app/api/analysis.py
