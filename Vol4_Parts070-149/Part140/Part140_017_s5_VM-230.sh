# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the API token principal_id migration
# Changes: none (read-only)

sed -n '1,100p' /opt/ai-defense-manager/app/services/api_tokens.py
