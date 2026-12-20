# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 3: Real Wazuh Alerts
# Section: 3.4 Alerts from the Last 24 Hours
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: count low-severity Wazuh events by rule and category
# Changes: none (read-only)
TOKEN="$(cat /root/ai-defense-client.token)" && curl -fsS -G http://127.0.0.1:8000/api/v1/wazuh/events -H "Authorization: Bearer ${TOKEN}" --data-urlencode 'limit=100' --data-urlencode 'since_minutes=1440' | /opt/ai-defense-manager/venv/bin/python -c 'import json,sys,collections; e=json.load(sys.stdin); c=collections.Counter((x.get("rule_id"),x.get("event_category"),x.get("event_summary")) for x in e); [print(n,"|",k[0],"|",k[1],"|",k[2]) for k,n in c.most_common(30)]'
