# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 2: The Security Analysis API Tests
# Section: 2.3 HTTP Tests
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: import the temporary DB and the API token management service
# Changes: one import line added to the shadow test file

sed -i '/from app.api.wazuh import analyze_wazuh_events/a from app.services import analysis_history, api_tokens' /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py
