# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 3: Tightening File Permissions
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the permission change of the shadow DB backups
# Changes: none (read-only)

stat -c '%a %U:%G %n' /var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db.pre-audit-principal-migration /var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.pre-executor-principal.db
