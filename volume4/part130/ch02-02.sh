# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 130 — Chapter 2: Classifying the Differences Between Production and the Shadow
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check differences of the whole app directory between production and the shadow
# Changes: none (read-only)

diff -qr /opt/ai-defense-manager/app /var/tmp/ai-defense-manager-shadow/app
