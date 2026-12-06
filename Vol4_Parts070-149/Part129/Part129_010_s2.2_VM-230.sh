# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: run the 4 direct API function tests
# Changes: none

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_security_analysis_api.TestSecurityAnalysisAPI -v
