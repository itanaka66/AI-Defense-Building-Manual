# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 1: The Notification Service
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && cat >> app/services/firewall_claim_notification.py <<'PY'


def enqueue_due_claim_notifications(
    conn: sqlite3.Connection,
    *,
    now: str,
    unknown_grace_seconds: int = 60,
    limit: int = 100,
) -> dict:
    """Enqueue due Claim lifecycle notifications in the caller's transaction."""
    from datetime import datetime, timedelta

    if not isinstance(conn, sqlite3.Connection) or not conn.in_transaction:
        raise ValueError("Active transaction required")
    if not isinstance(now, str) or not now:
        raise ValueError("Invalid current timestamp")
    if type(unknown_grace_seconds) is not int or unknown_grace_seconds < 1:
        raise ValueError("Invalid unknown grace period")
    if type(limit) is not int or not 1 <= limit <= 1000:
        raise ValueError("Invalid Claim notification limit")

    now_dt = datetime.fromisoformat(now)
    if now_dt.tzinfo is None or now_dt.utcoffset() is None:
        raise ValueError("Current timestamp must include timezone")

    rows = conn.execute(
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

    counts = {
        "claim_unknown": 0,
        "claim_recovery_required": 0,
        "claim_recovered_after_unknown": 0,
    }

    for row in rows:
        operation_id = row["operation_id"]
        claim_id = row["claim_id"]
        event_type = None
        occurred_at = now
        details = {}

        if row["status"] == "unknown":
            attempted_at = row["attempted_at"]
            if not isinstance(attempted_at, str) or not attempted_at:
                continue
            try:
                attempted_dt = datetime.fromisoformat(attempted_at)
                if attempted_dt.tzinfo is None or attempted_dt.utcoffset() is None:
                    continue
                due = now_dt >= attempted_dt + timedelta(
                    seconds=unknown_grace_seconds
                )
            except (TypeError, ValueError, OverflowError):
                continue
            if not due:
                continue
            event_type = "claim_unknown"
            occurred_at = attempted_at
            details = {"attempted_at": attempted_at}

        elif row["status"] == "recovery_required":
            event_type = "claim_recovery_required"
            details = {"recovery_reason": row["recovery_reason"]}

        elif row["status"] == "claimed":
            prior = conn.execute(
                """
                SELECT 1 FROM firewall_claim_notification_outbox
                WHERE claim_id = ? AND event_type = 'claim_unknown'
                LIMIT 1
                """,
                (claim_id,),
            ).fetchone()
            if prior is None:
                continue
            already_recovered = conn.execute(
                """
                SELECT 1 FROM firewall_claim_notification_outbox
                WHERE claim_id = ?
                  AND event_type = 'claim_recovered_after_unknown'
                LIMIT 1
                """,
                (claim_id,),
            ).fetchone()
            if already_recovered is not None:
                continue
            event_type = "claim_recovered_after_unknown"
            details = {
                "claimed_at": row["claimed_at"],
                "lease_expires_at": row["lease_expires_at"],
            }

        if enqueue_claim_notification(
            conn,
            claim_id=claim_id,
            operation_id=operation_id,
            event_type=event_type,
            occurred_at=occurred_at,
            payload=details,
        ):
            counts[event_type] += 1

    return counts
PY
