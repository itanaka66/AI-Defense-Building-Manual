# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.5 Classifying the ERROR Line
# Run on: security-core VM 220 (root)
# Script 11 of chapter 3 in this part

python3 - <<'PY'
import json
import re
from pathlib import Path

p = Path("/var/log/wazuh-indexer/wazuh-cluster_server.json")
terms = ("ai-defense-reader", "ai_defense_alerts_read")

with p.open(errors="replace") as f:
    for line in f:
        if not any(term in line.lower() for term in terms):
            continue
        try:
            obj = json.loads(line)
        except json.JSONDecodeError:
            continue
        if obj.get("level") != "ERROR":
            continue

        message = str(obj.get("message", ""))
        patterns = [
            r'(?i)\b(?:exception|error)\s*:\s*([A-Za-z0-9_.$]+)',
            r'(?i)\bstatus(?:_code)?\s*[=:]\s*(\d{3})',
            r'(?i)\bHTTP\s+(\d{3})\b',
            r'(?i)\b(?:denied|forbidden|unauthorized|bad request)\b',
            r'(?i)\b(?:GET|POST|PUT|DELETE)\s+(/[A-Za-z0-9_./?*-]*)',
        ]

        print("TIMESTAMP:", obj.get("timestamp"))
        for pattern in patterns:
            matches = re.findall(pattern, message)
            print("PATTERN_MATCH:", matches if matches else "none")
PY
