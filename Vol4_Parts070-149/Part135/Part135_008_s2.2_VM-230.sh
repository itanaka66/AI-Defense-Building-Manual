# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the pre-edit backups are identical
# Changes: none

cmp /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py.pre-audit-principal && cmp /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py.pre-audit-principal
