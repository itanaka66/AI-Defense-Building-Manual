# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 3: Tightening File Permissions
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: restrict access to the leftover log and PID files in the shadow
# Changes: only the mode of 2 files in the shadow, 644 → 600

chmod 600 /var/tmp/ai-defense-manager-shadow/data/uvicorn.log /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid
