# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check where API token initialization is called
# Changes: none (read-only)

grep -n 'initialize_api_token_store' /opt/ai-defense-manager/app/main.py /opt/ai-defense-manager/app/services/api_tokens.py
