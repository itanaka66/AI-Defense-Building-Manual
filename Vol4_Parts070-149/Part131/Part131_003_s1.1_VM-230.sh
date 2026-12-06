# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the content and difference of the added HTTPS validator
# Changes: none

sed -n '1,100p' /var/tmp/ai-defense-manager-shadow/app/core/config.py
