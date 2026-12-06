# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: rerun the production analysis API test that returned 502 earlier
# Changes: calls the analysis API once. An analysis history record may be written to the DB. No approval or defensive action is executed.
cd /opt/ai-defense-manager && TOKEN="$(cat /root/ai-defense-client.token)" && curl -sS -w '\nSTATUS: %{http_code}\n' -X POST http://127.0.0.1:8000/api/v1/analysis -H "Authorization: Bearer ${TOKEN}" -H 'Content-Type: application/json' -d '{"requested_language":"ja","events":[{"source":"wazuh","severity":"high","event_category":"authentication","event_summary":"Repeated authentication failures - production integration test","source_ip":"192.0.2.10"}]}'
