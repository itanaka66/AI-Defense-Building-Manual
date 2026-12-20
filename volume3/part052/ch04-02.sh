# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 4: Fetching Alerts Again
# Section: 4.2 Fetching Alerts
# Run on: VM 230
# Script 2 of chapter 4 in this part

echo "===== VM230: POST-FIX LIVE ALERT RETRIEVAL ====="

python3 - <<'PY'
import json
import ssl
import urllib.request
import urllib.error
from pathlib import Path

BASE = "https://192.168.0.220:8765"
CREDENTIALS = Path("/etc/ai-defense-manager/credentials")
ALLOWED = {
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
}

token = (CREDENTIALS / "relay-api.token").read_text().strip()
ca_file = CREDENTIALS / "relay-ca.crt"

context = ssl.create_default_context(cafile=str(ca_file))
url = BASE + "/v1/alerts?limit=10&since_minutes=15"
request = urllib.request.Request(
    url,
    headers={"Authorization": "Bearer " + token},
    method="GET",
)

try:
    with urllib.request.urlopen(
        request, context=context, timeout=20
    ) as response:
        status = response.status
        raw = response.read(2 * 1024 * 1024 + 1)

    print("HTTP_STATUS =", status)
    print("TLS_VERIFICATION = PASS")
    print("RESPONSE_SIZE_WITHIN_LIMIT =", len(raw) <= 2 * 1024 * 1024)

    if len(raw) > 2 * 1024 * 1024:
        print("RESULT = RESPONSE_TOO_LARGE")
    else:
        payload = json.loads(raw.decode("utf-8"))
        print("JSON_VALID = PASS")

        candidates = []

        def inspect(value, path="$"):
            if isinstance(value, dict):
                for key, child in value.items():
                    if key == "alerts" and isinstance(child, list):
                        candidates.append((path + ".alerts", child))
                    else:
                        inspect(child, path + "." + str(key))
            elif isinstance(value, list):
                for index, child in enumerate(value):
                    if isinstance(child, dict):
                        inspect(child, path + "[" + str(index) + "]")

        inspect(payload)

        if not isinstance(payload, dict):
            print("RESPONSE_SHAPE = UNEXPECTED")
        else:
            print("TOP_LEVEL_KEYS =", sorted(payload.keys()))

        if len(candidates) == 1:
            path, events = candidates[0]
            print("ALERT_COUNT =", len(events))

            valid = 0
            invalid = 0
            for event in events:
                if not isinstance(event, dict):
                    invalid += 1
                    continue
                if set(event).issubset(ALLOWED):
                    valid += 1
                else:
                    invalid += 1

            print("ALLOWLIST_VALID_EVENTS =", valid)
            print("INVALID_EVENTS =", invalid)
            print("ALLOWLIST_VALIDATION =", "PASS" if invalid == 0 else "FAIL")
            print("EVENT_VALUES_DISPLAYED = NO")
        else:
            print("ALERT_LIST_COUNT =", len(candidates))
            print("RESPONSE_SHAPE = NEEDS_REVIEW")

except urllib.error.HTTPError as exc:
    print("HTTP_STATUS =", exc.code)
    print("REQUEST_RESULT = HTTP_ERROR")
except Exception as exc:
    print("REQUEST_RESULT = FAILED")
    print("ERROR_TYPE =", type(exc).__name__)

print("DATABASE_WRITES = NO")
print("OLLAMA_REQUESTED = NO")
print("AI_ANALYSIS_REQUESTED = NO")
PY
