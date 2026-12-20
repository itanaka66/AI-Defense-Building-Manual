# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 2: Delivery and SMTP
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && cat >> app/services/firewall_claim_notification.py <<'PY'


def claim_due_firewall_claim_notifications(
    db_path: Path,
    now: str,
    limit: int = 10,
    lease_seconds: int = 120,
) -> list[dict]:
    from datetime import datetime, timedelta
    import uuid

    if type(limit) is not int or not 1 <= limit <= 100:
        raise ValueError("Invalid notification limit")
    if type(lease_seconds) is not int or lease_seconds < 1:
        raise ValueError("Invalid lease duration")
    now_dt = datetime.fromisoformat(now)
    if now_dt.tzinfo is None or now_dt.utcoffset() is None:
        raise ValueError("Timestamp must include timezone")
    lease_until = (now_dt + timedelta(seconds=lease_seconds)).isoformat()

    with _connect(Path(db_path)) as conn:
        conn.execute("BEGIN IMMEDIATE")
        rows = conn.execute(
            """
            SELECT id FROM firewall_claim_notification_outbox
            WHERE (status = 'pending' AND available_at <= ?)
               OR (status = 'sending' AND lease_until <= ?)
            ORDER BY id LIMIT ?
            """,
            (now, now, limit),
        ).fetchall()
        ids = [row["id"] for row in rows]
        for event_id in ids:
            conn.execute(
                """
                UPDATE firewall_claim_notification_outbox
                SET status = 'sending', attempts = attempts + 1,
                    lease_until = ?, lease_token = ?
                WHERE id = ?
                """,
                (lease_until, uuid.uuid4().hex, event_id),
            )
        if not ids:
            return []
        placeholders = ",".join("?" for _ in ids)
        claimed = conn.execute(
            f"""
            SELECT * FROM firewall_claim_notification_outbox
            WHERE id IN ({placeholders}) ORDER BY id
            """,
            ids,
        ).fetchall()
        return [dict(row) for row in claimed]


def mark_firewall_claim_notification_sent(
    db_path: Path,
    event_id: int,
    lease_token: str,
    sent_at: str,
) -> bool:
    with _connect(Path(db_path)) as conn:
        cursor = conn.execute(
            """
            UPDATE firewall_claim_notification_outbox
            SET status = 'sent', sent_at = ?, lease_until = NULL,
                lease_token = NULL, last_error = NULL
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            """,
            (sent_at, event_id, lease_token),
        )
        return cursor.rowcount == 1


def mark_firewall_claim_notification_failed(
    db_path: Path,
    event_id: int,
    lease_token: str,
    error_code: str,
    now: str,
    max_attempts: int = 5,
    base_delay_seconds: int = 30,
) -> str:
    from datetime import datetime, timedelta

    if type(max_attempts) is not int or max_attempts < 1:
        raise ValueError("Invalid maximum attempts")
    if type(base_delay_seconds) is not int or base_delay_seconds < 1:
        raise ValueError("Invalid retry delay")
    if not isinstance(error_code, str) or not error_code:
        raise ValueError("Invalid error code")
    now_dt = datetime.fromisoformat(now)
    if now_dt.tzinfo is None or now_dt.utcoffset() is None:
        raise ValueError("Timestamp must include timezone")

    with _connect(Path(db_path)) as conn:
        row = conn.execute(
            """
            SELECT attempts FROM firewall_claim_notification_outbox
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            """,
            (event_id, lease_token),
        ).fetchone()
        if row is None:
            raise ValueError("Notification is not currently claimed")
        if row["attempts"] >= max_attempts:
            status = "dead_letter"
            available_at = now
        else:
            status = "pending"
            delay = base_delay_seconds * (2 ** (row["attempts"] - 1))
            available_at = (
                now_dt + timedelta(seconds=delay)
            ).isoformat()
        conn.execute(
            """
            UPDATE firewall_claim_notification_outbox
            SET status = ?, available_at = ?, lease_until = NULL,
                lease_token = NULL, last_error = ?
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            """,
            (
                status, available_at, error_code[:128],
                event_id, lease_token,
            ),
        )
        return status
PY
