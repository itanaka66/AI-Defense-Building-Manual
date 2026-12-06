# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the DROP, copy and rename when rebuilding execution_records
# Changes: none

grep -n -A105 -B10 'def _migrate_execution_schema_in_transaction' /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py
