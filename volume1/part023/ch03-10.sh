# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.5 Classifying the ERROR Line
# Run on: security-core VM 220 (root)
# Script 10 of chapter 3 in this part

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

        message = str(obj.get("message", "")).lower()

        flags = {
            "permission_denied": any(x in message for x in (
                "no permissions", "permission denied", "forbidden"
            )),
            "authentication_failure": any(x in message for x in (
                "authentication failed", "unauthorized", "invalid credentials"
            )),
            "resource_not_found": any(x in message for x in (
                "not found", "does not exist"
            )),
            "internal_error": any(x in message for x in (
                "internal server error", "unexpected exception"
            )),
        }

        action = re.search(r'\[(indices:[a-z_/*-]+)\]', message)
        status = re.search(r'\b(401|403|404|500|502|503)\b', message)

        print({
            "timestamp": obj.get("timestamp"),
            "component": obj.get("component"),
            "message_length": len(message),
            "classification_flags": flags,
            "index_action": action.group(1) if action else None,
            "http_status_if_logged": status.group(1) if status else None
        })
PY
