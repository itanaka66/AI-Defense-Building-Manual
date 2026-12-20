# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 2: Fetching from the Relay and Converting to SecurityEvent
# Section: 2.1 The Shape of the Actual Data
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 2 in this part

python3 - <<'PY'
import json
import ssl
import urllib.request
from pathlib import Path

base = "https://192.168.0.220:8765"
credentials = Path("/etc/ai-defense-manager/credentials")
token = (credentials / "relay-api.token").read_text().strip()
context = ssl.create_default_context(cafile=str(credentials / "relay-ca.crt"))
request = urllib.request.Request(
    base + "/v1/alerts?limit=1&since_minutes=60",
    headers={"Authorization": f"Bearer {token}"},
)
with urllib.request.urlopen(request, context=context, timeout=10) as response:
    data = json.load(response)

print("STATUS: OK")
print("COUNT:", data.get("count"))
if data.get("alerts"):
    alert = data["alerts"][0]
    print("FIELDS:", sorted(alert.keys()))
    for key in ("timestamp", "rule.level", "rule.id", "rule.description",
                "agent.id", "agent.name", "manager.name", "location", "decoder.name"):
        value = alert.get(key)
        print(f"{key}: {value!r} ({type(value).__name__})")
PY
