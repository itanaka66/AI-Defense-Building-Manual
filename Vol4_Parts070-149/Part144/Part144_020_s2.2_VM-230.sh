# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the original Analysis API test
# Changes: creates 1 backup file

cp -a /opt/ai-defense-manager/tests/test_security_analysis_api.py /opt/ai-defense-manager/tests/test_security_analysis_api.py.pre-principal
