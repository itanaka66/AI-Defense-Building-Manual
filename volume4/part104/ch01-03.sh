# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 1: Adding principal_id to api_tokens
# Section: 1.2 Applying It to the Shadow DB
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow DB only
# Purpose: check adding principal_id and keeping existing tokens
# Read-only: no changes

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

path = "/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db"
conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
conn.row_factory = sqlite3.Row

columns = {
    row["name"]: row
    for row in conn.execute("PRAGMA table_info(api_tokens)")
}
print("PRINCIPAL_ID_EXISTS =", "principal_id" in columns)
print(
    "PRINCIPAL_ID_NULLABLE =",
    "principal_id" in columns and columns["principal_id"]["notnull"] == 0,
)
print("TOKEN_COUNT =", conn.execute(
    "SELECT COUNT(*) FROM api_tokens"
).fetchone()[0])

if "principal_id" in columns:
    print("ALL_EXISTING_PRINCIPALS_NULL =", conn.execute(
        "SELECT COUNT(*) FROM api_tokens WHERE principal_id IS NOT NULL"
    ).fetchone()[0] == 0)

conn.close()
PY
