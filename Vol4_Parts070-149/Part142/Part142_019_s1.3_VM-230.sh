# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the token tests initialize a temporary DB
# Changes: none

sed -n '1,45p' /opt/ai-defense-manager/tests/test_api_tokens.py
