# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the production destination is unused
# Changes: none

test ! -e /opt/ai-defense-manager/tests/test_action_approval_principal.py && echo "Target is absent"
