# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the implementation of require_identity
# Changes: none (read-only)

sed -n '1,190p' /opt/ai-defense-manager/app/core/api_auth.py
