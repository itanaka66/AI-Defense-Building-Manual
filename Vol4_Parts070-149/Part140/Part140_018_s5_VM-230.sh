# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference of the API token management module between production and the shadow
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/app/services/api_tokens.py /var/tmp/ai-defense-manager-shadow/app/services/api_tokens.py
