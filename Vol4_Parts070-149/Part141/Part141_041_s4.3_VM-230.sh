# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the API destination is unused
# Changes: none

test ! -e /opt/ai-defense-manager/app/api/execution_verifications.py && echo "Target is absent" || echo "Target already exists"
