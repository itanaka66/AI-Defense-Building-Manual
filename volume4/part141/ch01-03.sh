# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 1: The Recovery API
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production recovery API
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/app/api/recovery.py.pre-shadow-rollout && cp -a /opt/ai-defense-manager/app/api/recovery.py /opt/ai-defense-manager/app/api/recovery.py.pre-shadow-rollout && echo "Backup created"
