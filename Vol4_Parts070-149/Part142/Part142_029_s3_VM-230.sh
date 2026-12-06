# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the API token test differences
# Changes: none

diff -u /opt/ai-defense-manager/tests/test_api_tokens.py /var/tmp/ai-defense-manager-shadow/tests/test_api_tokens.py
