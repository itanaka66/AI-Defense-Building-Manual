# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the API authentication module
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/core/api_auth.py /var/tmp/api_auth.production.py
