# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 1: The Recovery API
# Run on: VM 230
# Script 7 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference between the production version and the version to install
# Changes: none

diff -u /opt/ai-defense-manager/app/api/recovery.py /var/tmp/recovery.production.py
