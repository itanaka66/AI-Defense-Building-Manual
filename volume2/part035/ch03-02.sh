# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 35 — Chapter 3: Checking the Production Values
# Section: 3.2 The Collector's Values
# Run on: pve
# Script 2 of chapter 3 in this part

pct exec 103 -- python3 -c '
import json, urllib.request, urllib.parse

base = "http://127.0.0.1:9090"
metrics = [
    "wazuh_collector_service_up",
    "wazuh_collector_restarts_total",
    "wazuh_collector_state_valid",
    "wazuh_collector_inode_match",
    "wazuh_collector_unread_bytes",
    "wazuh_collector_state_mtime_seconds",
]

for metric in metrics:
    params = urllib.parse.urlencode({"query": metric + "{job=\"security-core\"}"})
    url = base + "/api/v1/query?" + params
    with urllib.request.urlopen(url, timeout=5) as r:
        result = json.load(r)["data"]["result"]
    print("===== " + metric + " =====")
    if not result:
        print("MISSING")
    for item in result:
        print("value=", item["value"][1])
'
