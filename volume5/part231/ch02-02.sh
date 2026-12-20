# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 231 — Chapter 2: Time Inversion and Invalid JSON
# Run on: VM 230
# Script 2 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_claim_outbox.py")
s = p.read_text()

old = '''    if claimed_at <= 0 or now <= 0 or lease_expires_at - claimed_at != 30:
        raise FirewallClaimOutboxError("Invalid claim lease")
    if (not isinstance(response_json, str) or not response_json
            or len(response_json.encode("utf-8")) > 4096):
        raise FirewallClaimOutboxError("Invalid claim response")
'''

new = '''    if (claimed_at <= 0 or now < claimed_at or now <= 0
            or lease_expires_at - claimed_at != 30):
        raise FirewallClaimOutboxError("Invalid claim lease")
    if (not isinstance(response_json, str) or not response_json
            or len(response_json.encode("utf-8")) > 4096):
        raise FirewallClaimOutboxError("Invalid claim response")
    try:
        json.loads(response_json)
    except (ValueError, TypeError) as exc:
        raise FirewallClaimOutboxError("Invalid claim response JSON") from exc
'''

if s.count(old) != 1:
    raise SystemExit("Expected source block not found exactly once; no change made")

p.write_text(s.replace(old, new))
print("CLAIM_OUTBOX_SOURCE_UPDATED")
PY
