# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 1: Checking the Current State
# Section: 1.3 Where to Store It
# Run on: ai-defense-manager VM 230 (root)
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
import sqlite3

print("SQLITE_VERSION:", sqlite3.sqlite_version)
print("THREAD_SAFETY:", sqlite3.threadsafety)

conn = sqlite3.connect(":memory:")
print("JOURNAL_MODE:", conn.execute("PRAGMA journal_mode").fetchone()[0])
conn.close()

print("SQLITE_CHECK_OK")
PY
