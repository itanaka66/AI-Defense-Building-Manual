# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 120 — Chapter 3: DB Permissions and Journal Mode
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the SQLite journal mode of the shadow and production
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

paths = [
    "/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db",
    "/opt/ai-defense-manager/data/ai-defense.db",
]

for path in paths:
    conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
    try:
        mode = conn.execute("PRAGMA journal_mode").fetchone()[0]
        print(f"{path}: journal_mode={mode}")
    finally:
        conn.close()
PY
