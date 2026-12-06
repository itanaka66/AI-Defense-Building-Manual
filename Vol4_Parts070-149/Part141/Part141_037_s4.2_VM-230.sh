# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the staging file matches the shadow original
# Changes: none

cmp /var/tmp/execution_verification_service.production.py /var/tmp/ai-defense-manager-shadow/app/services/execution_verification_service.py && echo "Exact match"
