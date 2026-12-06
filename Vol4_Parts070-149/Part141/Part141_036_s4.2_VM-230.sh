# Run on: ai-defense-manager VM
# Run as: root
# Purpose: copy the verification service to a staging file for production
# Changes: creates only /var/tmp/execution_verification_service.production.py

cp -a /var/tmp/ai-defense-manager-shadow/app/services/execution_verification_service.py /var/tmp/execution_verification_service.production.py
