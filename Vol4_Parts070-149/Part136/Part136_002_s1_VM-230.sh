# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the pre-fix backup is identical
# Changes: none

cmp -s /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py.pre-audit-principal-write && echo "BACKUP_MATCH"
