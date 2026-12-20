# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.5 Fixing the Categories
# Run on: ai-defense-manager VM 230 (root)
# Script 9 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from datetime import datetime, timezone
from app.services.wazuh_relay import _convert_alert

cases = {
    "pvedaemon": "virtualization_management",
    "pam": "authentication",
    "sshd": "remote_access",
    "useradd": "account_management",
    "open-userdel": "account_management",
    "unknown-sensitive-hostname": "other",
}

for decoder, expected in cases.items():
    alert = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "rule.level": 5,
        "rule.id": "100001",
        "rule.description": "Test security event",
        "decoder.name": decoder,
    }
    event = _convert_alert(alert)
    assert event.event_category == expected, (
        decoder, event.event_category, expected
    )
    print(f"{decoder}: {event.event_category} OK")

print("PYTHON_COMPILE_AND_CATEGORY_TEST: OK")
PY
