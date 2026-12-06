# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the principal-aware Analysis API test
# Changes: test file only. The original is backed up

install -o root -g root -m 644 /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py /opt/ai-defense-manager/tests/test_security_analysis_api.py
