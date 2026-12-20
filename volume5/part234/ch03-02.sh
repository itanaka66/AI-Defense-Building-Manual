# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 234 — Chapter 3: Stopping Sending Safely
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

path = Path("app/cli/firewall_claim_transport.py")
source = path.read_text()
old = '''            try:
                sending = send_pending_claims(limit=args.limit)
            except Exception:
                sending = {"status": "worker_error"}
'''
new = '''            if reconciliation.get("status") == "worker_error":
                sending = {"status": "skipped_reconciliation_error"}
            else:
                try:
                    sending = send_pending_claims(limit=args.limit)
                except Exception:
                    sending = {"status": "worker_error"}
'''
if source.count(old) != 1:
    raise SystemExit("Expected sender block not found exactly once; no changes made")
path.write_text(source.replace(old, new))
print("CLAIM_TRANSPORT_FAIL_CLOSED_SOURCE_UPDATED")
PY
