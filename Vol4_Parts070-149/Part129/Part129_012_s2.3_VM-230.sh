# Run on: ai-defense-manager VM
# Run as: root
# Purpose: import the temporary DB and the API token management service
# Changes: one import line added to the shadow test file

sed -i '/from app.api.wazuh import analyze_wazuh_events/a from app.services import analysis_history, api_tokens' /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py
