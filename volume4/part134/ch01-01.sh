# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 134 — Chapter 1: Checking the Problem
# Section: 1.1 Foreign Keys and Rebuilding the Table
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the foreign key setting on DB connection
# Changes: none

grep -n -A35 -B8 'def _connection' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
