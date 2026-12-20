# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 2: Fixing the Shadow
# Section: 2.1 Fixing the Audit Log INSERT
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the audit log INSERT after the fix
# Changes: none (read-only)
sed -n '340,360p' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
