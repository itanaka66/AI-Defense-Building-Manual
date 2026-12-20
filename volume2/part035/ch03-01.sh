# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 35 — Chapter 3: Checking the Production Values
# Section: 3.1 The Wazuh Platform and the 16 Rules
# Run on: pve
# Script 1 of chapter 3 in this part

pct exec 103 -- python3 -c '
import json, urllib.request, urllib.parse

base = "http://127.0.0.1:9090"

def get(path, params=None):
    url = base + path
    if params:
        url += "?" + urllib.parse.urlencode(params)
    with urllib.request.urlopen(url, timeout=5) as r:
        return json.load(r)["data"]

def query(expr):
    return get("/api/v1/query", {"query": expr})["result"]

print("===== SECURITY-CORE SCRAPE =====")
for x in query("up{job=\"security-core\"}"):
    print(x["metric"].get("instance"), "UP=", x["value"][1])

print("===== WAZUH PLATFORM HEALTH =====")
for metric in ["wazuh_manager_up", "wazuh_indexer_up", "wazuh_dashboard_up", "wazuh_api_up"]:
    for x in query(metric + "{job=\"security-core\"}"):
        print(metric, "=", x["value"][1])

print("===== MANAGER DAEMONS =====")
daemons = query("wazuh_manager_daemon_up{job=\"security-core\"}")
print("DAEMON_COUNT:", len(daemons))
for x in sorted(daemons, key=lambda x: x["metric"].get("daemon", "")):
    print(x["metric"].get("daemon"), "=", x["value"][1])

print("===== PLATFORM METRICS AGE =====")
expr = "time() - node_textfile_mtime_seconds{job=\"security-core\",file=\"/var/lib/prometheus/node-exporter/wazuh_platform.prom\"}"
for x in query(expr):
    print("AGE_SECONDS:", x["value"][1])

print("===== LOADED ALERT RULES =====")
rules = get("/api/v1/rules", {"type": "alert"})
total = 0
for group in rules["groups"]:
    total += len(group["rules"])
    print("GROUP:", group["name"], "RULES:", len(group["rules"]))
    for rule in group["rules"]:
        print(rule["name"], "health=", rule.get("health"), "state=", rule.get("state"))
print("TOTAL_ALERT_RULES:", total)

print("===== ACTIVE ALERTS =====")
alerts = get("/api/v1/alerts")["alerts"]
active = [a for a in alerts if a.get("state") == "firing"]
print("FIRING_ALERT_COUNT:", len(active))
for alert in active:
    print(alert.get("labels", {}).get("alertname"), alert.get("labels", {}))
'
