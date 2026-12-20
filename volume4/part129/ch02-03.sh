# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 2: The Security Analysis API Tests
# Section: 2.2 Direct-Call Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: pass the shadow API's identity argument explicitly in direct calls
# Changes: only 4 places in the shadow test file

sed -i \
  -e 's/await create_analysis(request)/await create_analysis(request, identity={"token_id": "test-token", "principal_id": "test-principal"})/' \
  -e 's/await analyze_wazuh_events(request)/await analyze_wazuh_events(request, identity={"token_id": "test-token", "principal_id": "test-principal"})/' \
  /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py
