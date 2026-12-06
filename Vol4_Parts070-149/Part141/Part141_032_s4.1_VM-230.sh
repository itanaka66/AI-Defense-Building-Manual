# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check DB processing, independence checks and audit logging of the execution verification service
# Changes: none

sed -n '1,240p' /var/tmp/ai-defense-manager-shadow/app/services/execution_verification_service.py
