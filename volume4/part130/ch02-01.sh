# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 130 — Chapter 2: Classifying the Differences Between Production and the Shadow
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: get file lists to compare the file layout under app in production and the shadow
# Changes: none

find /opt/ai-defense-manager/app -type f ! -path '*/__pycache__/*' ! -name '*.pyc' -printf 'PRODUCTION %P\n'
find /var/tmp/ai-defense-manager-shadow/app -type f ! -path '*/__pycache__/*' ! -name '*.pyc' -printf 'SHADOW     %P\n'
