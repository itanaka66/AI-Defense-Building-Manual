# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 4: Putting It into Production
# Section: 4.1 Compatibility with the Production Schema
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== PRODUCTION-SCHEMA COMPATIBILITY TEST ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path

from app.services.dependency_history import (
    initialize_dependency_history,
    record_dependency_check,
    get_dependency_states,
    get_dependency_history,
)

healthy = {
    name: {"status": "ok", "code": "reachable", "latency_ms": 10}
    for name in ("database", "ollama", "wazuh_relay")
}
failed = {
    **healthy,
    "ollama": {
        "status": "unavailable",
        "code": "timeout",
        "latency_ms": 3000,
    },
}

with tempfile.TemporaryDirectory(prefix="dependency-history-") as tmp:
    db = Path(tmp) / "compat.db"

    with sqlite3.connect(db) as conn:
        conn.execute("""
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL,
                reason TEXT
            )
        """)

    initialize_dependency_history(db)

    first = record_dependency_check(
        db, failed, checked_at="2026-11-27T12:00:00Z"
    )
    second = record_dependency_check(
        db, failed, checked_at="2026-11-27T12:05:00Z"
    )
    third = record_dependency_check(
        db, healthy, checked_at="2026-11-27T12:10:00Z"
    )

    states = get_dependency_states(db)
    history = get_dependency_history(db, limit=20)

    with sqlite3.connect(db) as conn:
        audit = conn.execute("""
            SELECT action, target_type, target_id
            FROM audit_logs ORDER BY audit_id
        """).fetchall()

    print("FIRST_TRANSITIONS:", first["transitions"])
    print("SECOND_TRANSITIONS:", second["transitions"])
    print("RECOVERY_TRANSITIONS:", third["transitions"])
    print("OLLAMA_FINAL_STATE:", next(
        row for row in states if row["dependency"] == "ollama"
    ))
    print("HISTORY_ROWS:", len(history))
    print("AUDIT_ROWS:", audit)

    assert len(history) == 9
    assert len(audit) == 2
    assert audit[0] == ("dependency_down", "dependency", "ollama")
    assert audit[1] == ("dependency_up", "dependency", "ollama")
    assert next(
        row for row in states if row["dependency"] == "ollama"
    )["health_status"] == "up"

print("RESULT: PASS")
PY

echo
echo "===== TEST COMPLETE ====="
