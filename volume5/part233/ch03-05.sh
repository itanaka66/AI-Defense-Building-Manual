# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 3: Integrating into the Worker
# Run on: VM 230
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/notification_worker.py")
s = p.read_text()
old = '''    # Alternate the two outboxes to prevent either class from starving.
    for _ in range(limit):
        dependency_events = claim_due_notifications(
            db_path, _now(), limit=1, lease_seconds=120
        )
        if dependency_events:
            deliver(dependency_events[0], False)

        claim_events = claim_due_firewall_claim_notifications(
            db_path, _now(), limit=1, lease_seconds=120
        )
        if claim_events:
            deliver(claim_events[0], True)

        if not dependency_events and not claim_events:
            break
'''
new = '''    # Alternate priority while preserving the total delivery limit.
    for index in range(limit):
        sources = (
            ("claim", "dependency")
            if index % 2
            else ("dependency", "claim")
        )
        processed = False

        for source in sources:
            if source == "dependency":
                events = claim_due_notifications(
                    db_path, _now(), limit=1, lease_seconds=120
                )
                if events:
                    deliver(events[0], False)
                    processed = True
                    break
            else:
                events = claim_due_firewall_claim_notifications(
                    db_path, _now(), limit=1, lease_seconds=120
                )
                if events:
                    deliver(events[0], True)
                    processed = True
                    break

        if not processed:
            break
'''
if old not in s:
    raise SystemExit("Expected worker loop not found; no changes made")
p.write_text(s.replace(old, new, 1))
print("NOTIFICATION_WORKER_TOTAL_LIMIT_FIXED")
PY
