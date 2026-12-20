# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 136 — Chapter 1: Changing the Audit Function
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add principal saving to the shadow's audit helper
# Changes: only the shadow's app/services/execution_gateway.py. Production unchanged

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py"); s=p.read_text(); old="""def _audit(
    conn: sqlite3.Connection,
    actor: str,
    action: str,
    execution_id: str,
) -> None:
    conn.execute(
        \"\"\"
        INSERT INTO audit_logs (
            occurred_at, actor, action, target_type, target_id
        ) VALUES (?, ?, ?, '\''execution'\'', ?)
        \"\"\",
        (
            datetime.now(timezone.utc).isoformat(),
            actor,
            action,
            execution_id,
        ),
    )
"""; new="""def _audit(
    conn: sqlite3.Connection,
    actor: str,
    action: str,
    execution_id: str,
    actor_principal_id: str | None = None,
) -> None:
    conn.execute(
        \"\"\"
        INSERT INTO audit_logs (
            occurred_at, actor, action, target_type, target_id,
            actor_principal_id
        ) VALUES (?, ?, ?, '\''execution'\'', ?, ?)
        \"\"\",
        (
            datetime.now(timezone.utc).isoformat(),
            actor,
            action,
            execution_id,
            actor_principal_id,
        ),
    )
"""; assert s.count(old)==1, "expected exactly one _audit definition"; p.write_text(s.replace(old,new,1)); print("AUDIT_HELPER_UPDATED")'
