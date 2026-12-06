# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check differences for API token authentication and principal support
# Changes: none

diff -u /opt/ai-defense-manager/app/services/api_tokens.py /var/tmp/ai-defense-manager-shadow/app/services/api_tokens.py
