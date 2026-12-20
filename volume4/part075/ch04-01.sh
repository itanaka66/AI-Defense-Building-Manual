# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 4: Strengthening the IP Blocking Conditions
# Section: 4.1 Whether There Are High-Severity Events
# Run on: VM 230
# Script 1 of chapter 4 in this part

ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
import asyncio
from collections import Counter
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    print("===== HIGH-SEVERITY EVENT DISCOVERY =====")
    events = await fetch_wazuh_events(limit=100, since_minutes=1440)

    print(f"EVENT_COUNT={len(events)}")
    print(f"SEVERITY_COUNTS={dict(Counter(e.severity for e in events))}")
    print(f"CATEGORY_COUNTS={dict(Counter(e.event_category for e in events))}")
    print(f"RULE_ID_COUNTS={dict(Counter(e.rule_id or 'none' for e in events).most_common(20))}")

    high = [e for e in events if e.severity in ("high", "critical")]
    print(f"HIGH_CRITICAL_COUNT={len(high)}")
    print(f"HIGH_CRITICAL_RULE_IDS={dict(Counter(e.rule_id or 'none' for e in high))}")
    print(f"HIGH_CRITICAL_CATEGORIES={dict(Counter(e.event_category for e in high))}")

    print("DATABASE_ACCESS=NOT_PERFORMED")
    print("CONFIGURATION_CHANGE=NOT_PERFORMED")

asyncio.run(main())
PY
