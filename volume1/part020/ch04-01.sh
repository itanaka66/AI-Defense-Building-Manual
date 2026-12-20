# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 4: Checks
# Section: 4.1 Saved History
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import sqlite3
from collections import Counter

from app.services.analysis_history import DB_PATH
from app.services.event_sanitizer import sanitize_event_summary

db_uri = DB_PATH.resolve().as_uri() + "?mode=ro"

with sqlite3.connect(db_uri, uri=True) as conn:
    rows = conn.execute(
        "SELECT event_summary FROM analysis_evidence"
    ).fetchall()

total = len(rows)
needs_masking = 0
patterns = Counter()

for (original,) in rows:
    sanitized = sanitize_event_summary(original)

    if sanitized != original:
        needs_masking += 1
        for marker, label in (
            ("[REDACTED_SECRET]", "secret"),
            ("[REDACTED_EMAIL]", "email"),
            ("[REDACTED_IP]", "ip"),
            ("[REDACTED_EVENT]", "invalid_or_empty"),
        ):
            if marker in sanitized:
                patterns[label] += 1

print("DATABASE_READ_ONLY: YES")
print("EVIDENCE_ROWS_SCANNED:", total)
print("ROWS_REQUIRING_MASKING:", needs_masking)
print("DETECTION_COUNTS:", dict(patterns))
print("PRODUCTION_DATABASE_MODIFIED: NO")
PY
