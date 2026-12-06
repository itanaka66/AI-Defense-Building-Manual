# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production execution migration transaction
# Changes: none (read-only)

grep -n -A 100 '^def migrate_execution_schema' /opt/ai-defense-manager/app/services/execution_gateway.py
