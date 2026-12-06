# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: read test of production Wazuh alerts (last 60 minutes, up to 10)
# Changes: none (GET only)
TOKEN="$(cat /root/ai-defense-client.token)" && curl -sS -w '\nSTATUS: %{http_code}\n' -G http://127.0.0.1:8000/api/v1/wazuh/events -H "Authorization: Bearer ${TOKEN}" --data-urlencode 'limit=10' --data-urlencode 'since_minutes=60'
