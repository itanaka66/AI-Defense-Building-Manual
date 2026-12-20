# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 4: Restarting the Wazuh Manager
# Section: 4.4 Whether Events Reach VM 230
# Run on: VM 230
# Script 5 of chapter 4 in this part

echo "===== WAZUH RELAY EVENT RETRIEVAL TEST ====="

sudo -u ai-defense env PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
from collections import Counter

from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    try:
        events = await fetch_wazuh_events(limit=100, since_minutes=60)
    except Exception as exc:
        print("RELAY_FETCH=FAILED")
        print("ERROR_TYPE=" + type(exc).__name__)
        return

    print("RELAY_FETCH=SUCCESS")
    print("EVENT_COUNT=" + str(len(events)))
    print("AGENT_NAME_PRESENT=" + str(sum(bool(e.agent_name) for e in events)))
    print("SOURCE_IP_PRESENT=" + str(sum(bool(e.source_ip) for e in events)))
    print("DESTINATION_IP_PRESENT=" + str(sum(bool(e.destination_ip) for e in events)))
    print("SEVERITY_COUNTS=" + str(dict(Counter(e.severity for e in events))))
    timestamps = [e.observed_at.isoformat() for e in events if e.observed_at]
    print("OLDEST_EVENT=" + (min(timestamps) if timestamps else "NONE"))
    print("LATEST_EVENT=" + (max(timestamps) if timestamps else "NONE"))

asyncio.run(main())
PY

echo
echo "===== RETRIEVAL TEST COMPLETE ====="
