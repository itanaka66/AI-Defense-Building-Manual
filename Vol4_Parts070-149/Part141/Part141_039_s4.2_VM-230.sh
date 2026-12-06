# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production placement result
# Changes: none

stat -c '%U:%G %a %n' /opt/ai-defense-manager/app/services/execution_verification_service.py && cmp /var/tmp/execution_verification_service.production.py /opt/ai-defense-manager/app/services/execution_verification_service.py && echo "Exact match"
