# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the duplicate JSON response check was removed
# Changes: none

sed -n '180,202p' /var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py
