# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 1: The VM 230 Side
# Section: 1.3 Permissions of the Connection Details
# Run on: VM 230
# Script 4 of chapter 1 in this part

stat -c '%A %a %U:%G %n' /etc/ai-defense-manager /etc/ai-defense-manager/credentials /etc/ai-defense-manager/credentials/relay-ca.crt /etc/ai-defense-manager/credentials/relay-api.token
