# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the fix to the Wazuh analysis test calls
# Changes: none

grep -n -B2 -A2 'analyze_wazuh_events(request' /opt/ai-defense-manager/tests/test_security_analysis_api.py
