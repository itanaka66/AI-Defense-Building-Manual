# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 6: Data Types (Schemas)
# Section: 6.1 Security Events (security_event.py)
# Run on: VM 230 ai-defense-manager (root)
# Script 6 of chapter 6 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B - <<'PY'
import sys
sys.path.insert(0, "/opt/ai-defense-manager")

from app.schemas.security_event import SecurityEvent
from pydantic import ValidationError

base = {
    "source": "wazuh",
    "severity": "high",
    "event_category": "authentication",
    "event_summary": "Test event",
}

tests = [
    ("INVALID_IP_REJECTED", {**base, "source_ip": "invalid"}),
    ("EXTRA_FIELD_REJECTED", {**base, "full_log": "sensitive data"}),
]

for expected, data in tests:
    try:
        SecurityEvent(**data)
        print("FAILED:", expected)
    except ValidationError:
        print("PASS:", expected)
PY
