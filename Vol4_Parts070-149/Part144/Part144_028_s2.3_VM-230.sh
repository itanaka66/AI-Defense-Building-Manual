# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the identity argument to the direct-call Analysis API tests
# Changes: only the two relevant lines of test_security_analysis_api.py

sed -i 's/await create_analysis(request)/await create_analysis(request, identity={"token_id": "test-token", "principal_id": "test-principal"})/' /opt/ai-defense-manager/tests/test_security_analysis_api.py
