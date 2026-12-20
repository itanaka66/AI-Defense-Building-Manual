# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 2: The Schema Migration
# Section: 2.1 The Migration Code
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check all schema migrations included in the production DB initialization
# Changes: none (read-only)

sed -n '120,180p' /opt/ai-defense-manager/app/services/analysis_history.py && sed -n '65,115p' /opt/ai-defense-manager/app/services/execution_verification.py
