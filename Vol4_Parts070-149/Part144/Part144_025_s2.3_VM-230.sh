# Run on: ai-defense-manager VM
# Run as: root
# Purpose: align the test calls with the arguments of the production function
# Changes: only the two relevant lines of test_security_analysis_api.py

sed -i 's/, identity={"token_id": "test-token", "principal_id": "test-principal"}//' /opt/ai-defense-manager/tests/test_security_analysis_api.py
