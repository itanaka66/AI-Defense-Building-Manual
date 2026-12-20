# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 1: Fetching Alerts Once
# Section: 1.2 Trying to Fetch
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== VM230: ONE-TIME LIVE WAZUH EVENT FETCH ====="

cd /opt/ai-defense-manager || true

venv/bin/python - <<'PY'
import asyncio
from collections import Counter
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    events = await fetch_wazuh_events(limit=10, since_minutes=15)

    severity = Counter()
    categories = Counter()
    invalid = 0

    for event in events:
        try:
            severity[str(event.severity)] += 1
            categories[str(event.event_category)] += 1
            if not event.event_id or not event.observed_at:
                invalid += 1
        except Exception:
            invalid += 1

    print("FETCH=SUCCESS")
    print(f"EVENT_COUNT={len(events)}")
    print(f"SEVERITY_COUNTS={dict(sorted(severity.items()))}")
    print(f"CATEGORY_COUNTS={dict(sorted(categories.items()))}")
    print(f"INVALID_EVENT_COUNT={invalid}")
    print(f"LIMIT=10")
    print(f"WINDOW_MINUTES=15")
    print("EVENT_CONTENT_DISPLAYED=NO")
    print("AI_ANALYSIS=NOT_RUN")
    print("OLLAMA_REQUEST=NO")
    print("DATABASE_WRITE=NO")

asyncio.run(main())
PY
