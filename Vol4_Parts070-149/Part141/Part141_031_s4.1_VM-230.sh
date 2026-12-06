# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check authentication, input validation and exception handling of the execution verification API
# Changes: none

sed -n '1,220p' /var/tmp/ai-defense-manager-shadow/app/api/execution_verifications.py
