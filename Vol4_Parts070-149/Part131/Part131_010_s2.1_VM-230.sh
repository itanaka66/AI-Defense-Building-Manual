# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the result of inserting the JSON response check
# Changes: none

sed -n '175,205p' /var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py
