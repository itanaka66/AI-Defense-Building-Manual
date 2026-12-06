# Run on: ai-defense-manager VM
# Run as: root
# Purpose: remove the display of TOKEN_ID from the shadow CLI
# Changes: only the shadow's app/cli/api_tokens.py

sed -i '/print("TOKEN_ID=", token_id)/d; s/"TOKEN_ID={token_id} NAME={name!r} "/"NAME={name!r} "/' /var/tmp/ai-defense-manager-shadow/app/cli/api_tokens.py
