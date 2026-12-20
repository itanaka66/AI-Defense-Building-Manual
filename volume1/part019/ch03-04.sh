# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.3 Examining the Actual Categories
# Run on: ai-defense-manager VM 230 (root)
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
import asyncio
from collections import Counter
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    events = await fetch_wazuh_events(limit=50, since_minutes=1440)
    categories = Counter(event.event_category for event in events)
    print("EVENT_COUNT:", len(events))
    print("CATEGORY_COUNTS:")
    for category, count in sorted(categories.items()):
        print(f"{category!r}: {count}")

asyncio.run(main())
PY
