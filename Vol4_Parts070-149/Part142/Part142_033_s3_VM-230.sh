# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the destination for the added test
# Changes: none

test ! -e /opt/ai-defense-manager/tests/test_api_tokens_principal.py && echo "Target is available"
