# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the whole shadow migration wrapper function
# Changes: none (read-only)

sed -n '163,185p' /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py
