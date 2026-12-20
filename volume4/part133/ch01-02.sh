# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 133 — Chapter 1: Checking the Migration
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the DB schema migration of audit_logs.reason
# Changes: none

sed -n '125,165p' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
