# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm exact match with the shadow version
# Changes: none

cmp /var/tmp/ai-defense-manager-shadow/tests/test_approval_integration.py /var/tmp/test_approval_integration.production.py
