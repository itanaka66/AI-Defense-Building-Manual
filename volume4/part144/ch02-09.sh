# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 2: The Analysis API and Wazuh API Tests
# Section: 2.3 Fixing the Calls in the Analysis API Test
# Run on: VM 230
# Script 9 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: align the test calls with the arguments of the production function
# Changes: only the two relevant lines of test_security_analysis_api.py

sed -i 's/, identity={"token_id": "test-token", "principal_id": "test-principal"}//' /opt/ai-defense-manager/tests/test_security_analysis_api.py
