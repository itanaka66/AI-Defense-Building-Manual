# Run on: ai-defense-manager VM
# Run as: root
# Purpose: identify where the shadow execution verification API is implemented
# Changes: none

grep -R -n --include='*.py' -E 'execution-verifications|verify_execution|execution_verification' /var/tmp/ai-defense-manager-shadow/app
