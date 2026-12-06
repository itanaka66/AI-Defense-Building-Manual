# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the shadow API token management module
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/services/api_tokens.py /var/tmp/api_tokens.production.py
