# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the schema initialization and trigger creation order
# Changes: none (read-only)

sed -n '1,240p' /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py
