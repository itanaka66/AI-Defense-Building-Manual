# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 3: Analyzing Real Events Once
# Section: 3.1 Checks Just Before
# Run on: VM 230
# Script 1 of chapter 3 in this part

ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
import asyncio
from collections import Counter

import httpx

from app.core.config import settings
from app.services.wazuh_relay import fetch_wazuh_events
from app.services.ai_analysis import MODEL_NAME, _build_event_payload

async def main():
    print("===== 1. OLLAMA MODEL AVAILABILITY =====")
    url = f"{str(settings.ollama_base_url).rstrip('/')}/api/tags"
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.get(url)
            response.raise_for_status()
            models = response.json().get("models", [])
        names = [item.get("name", "") for item in models]
        matches = [name for name in names if name == MODEL_NAME or name.startswith(MODEL_NAME + ":")]
        print(f"EXPECTED_MODEL={MODEL_NAME}")
        print(f"MODEL_PRESENT={bool(matches)}")
        print(f"AVAILABLE_MODEL_COUNT={len(names)}")
    except Exception as exc:
        print(f"OLLAMA_PREFLIGHT=FAILED ({type(exc).__name__})")
        return

    print()
    print("===== 2. LIVE WAZUH EVENT PREFLIGHT =====")
    try:
        events = await fetch_wazuh_events(limit=20, since_minutes=60)
        print(f"EVENT_COUNT={len(events)}")
        print(f"SEVERITIES={dict(Counter(e.severity for e in events))}")
        print(f"CATEGORIES={dict(Counter(e.event_category for e in events))}")
        print(f"EVENTS_WITH_AGENT_ID={sum(e.agent_id is not None for e in events)}")
        print(f"EVENTS_WITH_AGENT_NAME={sum(e.agent_name is not None for e in events)}")
        print(f"EVENTS_WITH_SOURCE_IP={sum(e.source_ip is not None for e in events)}")
        print(f"EVENTS_WITH_DESTINATION_IP={sum(e.destination_ip is not None for e in events)}")

        converted = 0
        rejected = 0
        for event in events:
            try:
                _build_event_payload(event)
                converted += 1
            except Exception:
                rejected += 1

        print(f"AI_PAYLOAD_READY={converted}")
        print(f"AI_PAYLOAD_REJECTED={rejected}")
    except Exception as exc:
        print(f"RELAY_PREFLIGHT=FAILED ({type(exc).__name__})")

asyncio.run(main())
PY
