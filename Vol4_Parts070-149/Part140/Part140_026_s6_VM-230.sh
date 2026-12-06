# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the shadow authentication dependencies
# Changes: none (read-only)

sed -n '1,240p' /var/tmp/ai-defense-manager-shadow/app/core/api_auth.py
