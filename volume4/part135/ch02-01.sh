# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 2: Recording the Principal ID in the Recovery Audit Log
# Section: 2.2 The Change
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the 2 target files before editing
# Changes: creates 2 backup files in the shadow

cp -a /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py.pre-audit-principal
cp -a /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py.pre-audit-principal
