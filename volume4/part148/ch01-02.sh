# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 1: Cause
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: locate the shadow AI analysis test files
# Changes: none (read-only)
find /var/tmp/ai-defense-manager-shadow/tests -maxdepth 1 -type f -name '*analysis*' -print
