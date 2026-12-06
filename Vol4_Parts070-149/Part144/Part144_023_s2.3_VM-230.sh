# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the argument definition of the Wazuh analysis function
# Changes: none

grep -n -B4 -A12 'def analyze_wazuh_events' /opt/ai-defense-manager/app/api/wazuh.py
