# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 3: Real Wazuh Alerts
# Section: 3.4 Alerts from the Last 24 Hours
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: count Wazuh alerts from the last 24 hours by severity
# Changes: none (read-only)
TOKEN="$(cat /root/ai-defense-client.token)" && curl -fsS -G http://127.0.0.1:8000/api/v1/wazuh/events -H "Authorization: Bearer ${TOKEN}" --data-urlencode 'limit=100' --data-urlencode 'since_minutes=1440' | /opt/ai-defense-manager/venv/bin/python -c 'import json,sys,collections; events=json.load(sys.stdin); print("total:",len(events)); print("severity_counts:",dict(collections.Counter(e.get("severity") for e in events))); print("high_or_critical:"); [print(json.dumps({"observed_at":e.get("observed_at"),"severity":e.get("severity"),"rule_id":e.get("rule_id"),"category":e.get("event_category"),"summary":e.get("event_summary"),"source_ip":e.get("source_ip")},ensure_ascii=False)) for e in events if e.get("severity") in ("high","critical")]'
