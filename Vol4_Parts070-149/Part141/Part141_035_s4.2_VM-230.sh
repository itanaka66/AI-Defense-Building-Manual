# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the verification service destination is unused
# Changes: none

test ! -e /opt/ai-defense-manager/app/services/execution_verification_service.py && echo "Target is absent" || echo "Target already exists"
