# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the applied result, owner and permissions in production
# Changes: none (read-only)

cmp /var/tmp/api_tokens.production.py /opt/ai-defense-manager/app/services/api_tokens.py && stat -c '%U:%G %a %n' /opt/ai-defense-manager/app/services/api_tokens.py
