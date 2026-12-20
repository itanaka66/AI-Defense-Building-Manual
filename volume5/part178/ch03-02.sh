# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 178 — Chapter 3: Matching the Outbox and the Type of the State
# Section: 3.2 Fixing
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_lifecycle.py")
s = p.read_text()

old = '''    if expected_status not in STATUSES or new_status not in STATUSES:
        raise FirewallLifecycleError("Invalid lifecycle status")
'''
new = '''    if (
        not isinstance(expected_status, str)
        or not isinstance(new_status, str)
        or expected_status not in STATUSES
        or new_status not in STATUSES
    ):
        raise FirewallLifecycleError("Invalid lifecycle status")
'''
if s.count(old) != 1:
    raise SystemExit("Status validation target mismatch; no change made")
s = s.replace(old, new)

old = '''        row = conn.execute(
            "SELECT request_digest, status FROM firewall_lifecycle WHERE operation_id = ?",
            (operation_id,),
        ).fetchone()
        if row is None or row["request_digest"] != request_digest:
            raise FirewallLifecycleError("Lifecycle identity conflict")
'''
new = '''        outbox = conn.execute(
            "SELECT request_digest FROM firewall_authorization_outbox "
            "WHERE operation_id = ?",
            (operation_id,),
        ).fetchone()
        if outbox is None or outbox["request_digest"] != request_digest:
            raise FirewallLifecycleError("Authorization Outbox identity conflict")

        row = conn.execute(
            "SELECT request_digest, status FROM firewall_lifecycle WHERE operation_id = ?",
            (operation_id,),
        ).fetchone()
        if row is None or row["request_digest"] != request_digest:
            raise FirewallLifecycleError("Lifecycle identity conflict")
'''
if s.count(old) != 1:
    raise SystemExit("Lifecycle identity target mismatch; no change made")
s = s.replace(old, new)

p.write_text(s)
print("PATCHED: Outbox digest revalidation and status type validation")
PY
