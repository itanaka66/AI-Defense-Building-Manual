# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 3: Tightening File Permissions
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check for uvicorn processes running the shadow directory
# Changes: none (read-only)

ps -eo pid,user,args | grep '[u]vicorn'
