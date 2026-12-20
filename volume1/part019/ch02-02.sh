# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 2: Sending Only Six Fields to the LLM
# Section: 2.2 Deciding the Fields to Send
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/ai_analysis.py")
source = path.read_text(encoding="utf-8")

old = '''                "content": json.dumps(
                    request.model_dump(mode="json"),
                    ensure_ascii=False,
                ),'''

new = '''                "content": json.dumps(
                    {
                        "requested_language": request.requested_language,
                        "events": [
                            {
                                "event_id": str(event.event_id),
                                "observed_at": event.observed_at.isoformat(),
                                "severity": event.severity,
                                "rule_id": event.rule_id,
                                "event_category": event.event_category,
                                "event_summary": event.event_summary,
                            }
                            for event in request.events
                        ],
                    },
                    ensure_ascii=False,
                ),'''

if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: expected source block not found exactly once")

path.write_text(source.replace(old, new), encoding="utf-8")
print("LLM_INPUT_ALLOWLIST_PATCH: OK")
PY
