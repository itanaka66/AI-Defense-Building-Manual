# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check for uvicorn processes running the shadow directory
# Changes: none (read-only)

ps -eo pid,user,args | grep '[u]vicorn'
