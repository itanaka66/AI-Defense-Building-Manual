# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check principal passing in all audit calls
# Changes: none

grep -n -A 2 '_audit(' /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py
