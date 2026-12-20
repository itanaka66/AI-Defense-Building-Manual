# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 2: Recording the Principal ID in the Recovery Audit Log
# Section: 2.2 The Change
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: review the change difference
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py.pre-audit-principal /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
diff -u /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py.pre-audit-principal /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py
