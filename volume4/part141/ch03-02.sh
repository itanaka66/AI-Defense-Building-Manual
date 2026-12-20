# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 3: The Analysis API
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production analysis API
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/app/api/analysis.py.pre-shadow-rollout && cp -a /opt/ai-defense-manager/app/api/analysis.py /opt/ai-defense-manager/app/api/analysis.py.pre-shadow-rollout && echo "Backup created"
