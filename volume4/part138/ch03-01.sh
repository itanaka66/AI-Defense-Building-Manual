# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 3: Tightening File Permissions
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check owners and permissions of tokens, DB, logs and backups in the shadow
# Changes: none (read only). File contents are not displayed

stat -c '%a %U:%G %n' /var/tmp/ai-defense-manager-shadow/data/test-analyze-token.txt /var/tmp/ai-defense-manager-shadow/data/uvicorn.log /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid /var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db /var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db.pre-audit-principal-migration /var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.pre-executor-principal.db
