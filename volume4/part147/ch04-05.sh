# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 4: Restarting the Service and Checking
# Section: 4.2 Confirming on the Production API
# Run on: VM 230
# Script 5 of chapter 4 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: live check of the production analysis API and audit log saving
# Changes: adds test records to the analysis history and audit log (no defensive action is executed)
cd /opt/ai-defense-manager && TOKEN="$(cat /root/ai-defense-client.token)" && curl -sS -w '\nSTATUS: %{http_code}\n' -X POST http://127.0.0.1:8000/api/v1/analysis -H "Authorization: Bearer ${TOKEN}" -H 'Content-Type: application/json' -d '{"requested_language":"ja","events":[{"source":"wazuh","severity":"high","event_category":"authentication","event_summary":"Audit principal persistence production verification","source_ip":"192.0.2.10"}]}'
