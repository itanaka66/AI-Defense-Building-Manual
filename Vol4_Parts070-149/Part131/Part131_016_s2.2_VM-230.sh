# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the change to exception handling when reading the token
# Changes: none

sed -n '148,160p' /var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py
