# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the implementation of authenticate_token
# Changes: none (read-only)

grep -n -A85 '^def authenticate_token' /opt/ai-defense-manager/app/services/api_tokens.py
