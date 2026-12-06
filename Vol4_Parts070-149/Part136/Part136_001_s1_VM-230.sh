# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the shadow source before fixing the execution gateway
# Changes: creates 1 new shadow backup file. Source and production unchanged

cp -a /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py.pre-audit-principal-write
