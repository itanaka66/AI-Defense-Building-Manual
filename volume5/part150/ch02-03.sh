# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 150 — Chapter 2: Recording the User IP in a Diagnostic Log
# Section: 2.3 Checking the Syntax and Applying
# Run on: PVE host
# Script 3 of chapter 2 in this part

# Run on: Proxmox VE host pve
# Run as: root
# Purpose: verify the syntax of the added diagnostic settings and whether they load
# Change: none (configuration test only)
pct exec 401 -- nginx -t
