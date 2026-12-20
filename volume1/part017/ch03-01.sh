# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 3: Checking over HTTP
# Section: 3.1 Fetching Alerts
# Run on: VM 230
# Script 1 of chapter 3 in this part

curl --fail --silent --show-error --max-time 20 \
  'http://127.0.0.1:8000/api/v1/wazuh/events?limit=5&since_minutes=60' \
  | ./venv/bin/python -c 'import json,sys; data=json.load(sys.stdin); print("EVENT_COUNT:",len(data)); [print({"severity":e["severity"],"rule_id":e["rule_id"],"agent_name":e["agent_name"],"event_category":e["event_category"],"event_summary":e["event_summary"]}) for e in data]; print("WAZUH_HTTP_API_OK")'
