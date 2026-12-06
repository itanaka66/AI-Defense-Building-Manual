# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the verified API token management module to production
# Changes: replaces production's api_tokens.py

install -o root -g ai-defense -m 640 /var/tmp/api_tokens.production.py /opt/ai-defense-manager/app/services/api_tokens.py
