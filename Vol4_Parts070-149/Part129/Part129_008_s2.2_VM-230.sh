# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the test file in the shadow before editing
# Changes: one backup file created in the shadow

cp -p /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py.pre-auth-fix
