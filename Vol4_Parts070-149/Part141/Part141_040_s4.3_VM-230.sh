# Run on: ai-defense-manager VM
# Run as: root
# Purpose: copy the execution verification API to a staging file for production
# Changes: creates only /var/tmp/execution_verifications.production.py

cp -a /var/tmp/ai-defense-manager-shadow/app/api/execution_verifications.py /var/tmp/execution_verifications.production.py
