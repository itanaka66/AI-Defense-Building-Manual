cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
import asyncio
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    events = await fetch_wazuh_events(limit=5, since_minutes=60)
    print("EVENT_COUNT:", len(events))
    for event in events:
        print({
            "source": event.source,
            "severity": event.severity,
            "rule_id": event.rule_id,
            "agent_id": event.agent_id,
            "agent_name": event.agent_name,
            "event_category": event.event_category,
            "event_summary": event.event_summary,
            "observed_at": event.observed_at.isoformat(),
            "source_ip": event.source_ip,
        })
    print("SECURITY_EVENT_CONVERSION_OK")

asyncio.run(main())
PY
