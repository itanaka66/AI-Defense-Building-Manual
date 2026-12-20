# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 4: Applying It to the Relay and Fetching
# Section: 4.3 Fetching from VM 230
# Run on: VM 230
# Script 7 of chapter 4 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== VM230: READ-ONLY RELAY FIELD-FLOW TEST (24H) ====="

PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    try:
        events = await fetch_wazuh_events(limit=100, since_minutes=1440)

        print("RELAY_GET=SUCCESS")
        print("LOOKBACK_MINUTES=1440")
        print(f"EVENT_COUNT={len(events)}")
        print(f"AGENT_NAME_PRESENT={sum(bool(e.agent_name) for e in events)}")
        print(f"SOURCE_IP_PRESENT={sum(bool(e.source_ip) for e in events)}")
        print(f"DESTINATION_IP_PRESENT={sum(bool(e.destination_ip) for e in events)}")
        print(f"EVENTS_WITH_ANY_NEW_FIELD={sum(bool(e.agent_name or e.source_ip or e.destination_ip) for e in events)}")

    except Exception as exc:
        print("RELAY_GET=FAILED")
        print(f"ERROR_TYPE={type(exc).__name__}")
        print(f"ERROR_MESSAGE={str(exc)[:300]}")

asyncio.run(main())
PY

echo
echo "===== SERVICE STATE ====="
systemctl is-active ai-defense-manager.service
echo "===== TEST COMPLETE ====="
