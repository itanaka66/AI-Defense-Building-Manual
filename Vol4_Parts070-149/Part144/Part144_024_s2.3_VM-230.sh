# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check where the identity argument is passed to the Wazuh analysis function
# Changes: none

grep -n -B2 -A2 'analyze_wazuh_events(request' /opt/ai-defense-manager/tests/test_security_analysis_api.py
