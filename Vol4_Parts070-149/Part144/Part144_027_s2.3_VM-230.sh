# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the direct calls to create_analysis
# Changes: none

grep -n -B3 -A3 'create_analysis(request' /opt/ai-defense-manager/tests/test_security_analysis_api.py
