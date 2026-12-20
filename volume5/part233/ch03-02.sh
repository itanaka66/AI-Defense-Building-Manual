# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 3: Integrating into the Worker
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_notification_worker.py")
s = p.read_text()
s = s.replace(
    "from app.services.firewall_claim_outbox import initialize_claim_schema",
    "from app.services.firewall_claim_outbox import initialize_schema as initialize_claim_schema",
)
if "initialize_claim_schema" not in s:
    raise SystemExit("Expected import not found; no changes made")
p.write_text(s)
print("CLAIM_SCHEMA_IMPORT_FIXED")
PY
