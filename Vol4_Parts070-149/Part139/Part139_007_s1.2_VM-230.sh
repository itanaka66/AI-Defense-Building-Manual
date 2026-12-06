# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify principal_id linkage in the analysis API
# Changes: none (test run. No effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_analysis_identity_api tests.test_security_analysis_api tests.test_wazuh_analysis_identity_api -q'
