# Run on: ai-defense-manager VM
# Run as: root
# Purpose: identify where the execution verification API is implemented
# Changes: none

grep -R -n --include='*.py' -E 'execution-verifications|verify_execution|execution_verification' /opt/ai-defense-manager/app
