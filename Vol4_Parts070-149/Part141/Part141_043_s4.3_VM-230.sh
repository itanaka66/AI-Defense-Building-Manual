# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production API placement result
# Changes: none

stat -c '%U:%G %a %n' /opt/ai-defense-manager/app/api/execution_verifications.py && cmp /var/tmp/execution_verifications.production.py /opt/ai-defense-manager/app/api/execution_verifications.py && echo "Exact match"
