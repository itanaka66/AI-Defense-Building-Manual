# Run on: ai-defense-manager VM
# Run as: root
# Purpose: restrict access to the shadow DB backups to root
# Changes: only the mode of 2 backup files in the shadow, 644 → 600

chmod 600 /var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db.pre-audit-principal-migration /var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.pre-executor-principal.db
