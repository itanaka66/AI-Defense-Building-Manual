# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 5: Adding Tests
# Run on: VM 230
# Script 3 of chapter 5 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_claim_notification.py")
s = p.read_text()
old = '''    rows = conn.execute(
        """
        SELECT operation_id, claim_id, status, attempted_at,
               recovery_reason, claimed_at, lease_expires_at
        FROM firewall_claim_outbox
        WHERE status IN ('unknown', 'recovery_required', 'claimed')
        ORDER BY created_at, operation_id
        LIMIT ?
        """,
        (limit,),
    ).fetchall()
'''
new = '''    unknown_cutoff = (
        now_dt - timedelta(seconds=unknown_grace_seconds)
    ).isoformat()

    rows = conn.execute(
        """
        SELECT c.operation_id, c.claim_id, c.status, c.attempted_at,
               c.recovery_reason, c.claimed_at, c.lease_expires_at
        FROM firewall_claim_outbox AS c
        WHERE
            c.status = 'recovery_required'
            OR (
                c.status = 'unknown'
                AND c.attempted_at IS NOT NULL
                AND julianday(c.attempted_at) <= julianday(?)
            )
            OR (
                c.status = 'claimed'
                AND EXISTS (
                    SELECT 1
                    FROM firewall_claim_notification_outbox AS n
                    WHERE n.claim_id = c.claim_id
                      AND n.event_type = 'claim_unknown'
                )
                AND NOT EXISTS (
                    SELECT 1
                    FROM firewall_claim_notification_outbox AS n
                    WHERE n.claim_id = c.claim_id
                      AND n.event_type = 'claim_recovered_after_unknown'
                )
            )
        ORDER BY c.created_at, c.operation_id
        LIMIT ?
        """,
        (unknown_cutoff, limit),
    ).fetchall()
'''
if old not in s:
    raise SystemExit("Expected candidate query not found; no changes made")
p.write_text(s.replace(old, new, 1))
print("CLAIM_NOTIFICATION_CANDIDATE_FILTER_FIXED")
PY
