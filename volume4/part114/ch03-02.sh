# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 3: Checking the Differences from Production
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production/shadow diff of main.py
# Changes: none (read-only)

diff -u \
  /opt/ai-defense-manager/app/main.py \
  /var/tmp/ai-defense-manager-shadow/app/main.py
