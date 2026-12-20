# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 5: Calling the Relay from VM 230
# Section: 5.2 /v1/alerts
# Run on: VM 230
# Script 2 of chapter 5 in this part

python3 - <<'PY'
import json
import ssl
import urllib.request

base = "/etc/ai-defense-manager/credentials"
with open(base + "/relay-api.token") as f:
    token = f.read().strip()

ctx = ssl.create_default_context(cafile=base + "/relay-ca.crt")
req = urllib.request.Request(
    "https://192.168.0.220:8765/v1/alerts?limit=5&since_minutes=60",
    headers={"Authorization": "Bearer " + token},
)
with urllib.request.urlopen(req, context=ctx, timeout=15) as r:
    data = json.loads(r.read())
    print("HTTP_STATUS:", r.status)
    print("COUNT:", data.get("count"))
    alerts = data.get("alerts", [])
    print("ALERTS_RETURNED:", len(alerts))
    for i, alert in enumerate(alerts):
        print("ALERT", i + 1, "FIELDS:", sorted(alert.keys()))
        print("RULE_FIELDS:", sorted(alert.get("rule", {}).keys()))
        print("AGENT_FIELDS:", sorted(alert.get("agent", {}).keys()))
PY
