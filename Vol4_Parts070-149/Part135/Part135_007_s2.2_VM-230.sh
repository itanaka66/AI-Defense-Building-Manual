# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the 2 target files before editing
# Changes: creates 2 backup files in the shadow

cp -a /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py.pre-audit-principal
cp -a /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py.pre-audit-principal
