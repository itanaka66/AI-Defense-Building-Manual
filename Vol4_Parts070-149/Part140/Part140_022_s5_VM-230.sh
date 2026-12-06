# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference between the production version and the verified staging version
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/app/services/api_tokens.py /var/tmp/api_tokens.production.py
