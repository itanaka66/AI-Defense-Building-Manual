# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the fix to the create_analysis calls
# Changes: none

grep -n -B2 -A2 'create_analysis(request' /opt/ai-defense-manager/tests/test_security_analysis_api.py
