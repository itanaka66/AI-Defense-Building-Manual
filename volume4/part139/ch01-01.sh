# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 1: Checking the Differing Files
# Section: 1.1 Number of Differences
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the number of differing files under app between production and the shadow
# Changes: none (read-only)

diff -qr /opt/ai-defense-manager/app /var/tmp/ai-defense-manager-shadow/app | wc -l
