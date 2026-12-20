# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 4: Analysis History
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the production analysis history service before changing it
# Changes: creates 1 backup file. No change to production itself or the DB

cp -a /opt/ai-defense-manager/app/services/analysis_history.py /opt/ai-defense-manager/app/services/analysis_history.py.pre-shadow-rollout
