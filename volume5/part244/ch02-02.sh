# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 244 — Chapter 2: Going Through over SSH
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 - <<'PY'
import sqlite3

db = "/var/lib/firewall-executor-test/data/state.db"
operation_id = "b9e6488c-d08b-4268-b287-f15d965a3eef"

conn = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
conn.execute("PRAGMA query_only=ON")

for table in ("operations", "execution_claims", "audit_events"):
    print(f"\n[{table}]")
    columns = [r[1] for r in conn.execute(f"PRAGMA table_info({table})")]
    print("COLUMNS=", columns)

    if table == "operations":
        rows = conn.execute(
            "SELECT * FROM operations WHERE operation_id=?",
            (operation_id,)
        ).fetchall()
    elif table == "execution_claims":
        rows = conn.execute(
            "SELECT * FROM execution_claims WHERE operation_id=?",
            (operation_id,)
        ).fetchall()
    else:
        rows = conn.execute(
            "SELECT * FROM audit_events WHERE operation_id=? ORDER BY event_at",
            (operation_id,)
        ).fetchall()

    for row in rows:
        print(dict(zip(columns, row)))

conn.close()
print("\nREAD_ONLY_AUDIT_COMPLETE")
PY
