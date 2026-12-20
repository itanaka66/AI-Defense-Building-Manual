# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 3: Real Wazuh Alerts
# Section: 3.3 Analyzing the Alerts with the AI
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: production AI analysis of 4 real Wazuh alerts
# Changes: saves the analysis history to the DB. No defensive action or approval
TOKEN="$(cat /root/ai-defense-client.token)" && curl -sS -w '\nSTATUS: %{http_code}\n' -X POST http://127.0.0.1:8000/api/v1/wazuh/analyze -H "Authorization: Bearer ${TOKEN}" -H 'Content-Type: application/json' -d '{"limit":10,"since_minutes":60,"requested_language":"ja"}'
