# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 110 — Chapter 1: The State of Production
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: production /opt/ai-defense-manager and shadow
# Purpose: preliminary check of production source, DB schema and service state
# No changes: read-only. Production and shadow DBs and services are not changed

cd /opt/ai-defense-manager

echo "===== PRODUCTION SERVICE ====="
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  --property=MainPID --property=User --property=ActiveEnterTimestamp

echo "===== SOURCE FILE HASHES ====="
sha256sum \
  app/services/analysis_history.py \
  app/api/analysis.py \
  app/api/wazuh.py

echo "===== SHADOW FILE HASHES ====="
cd /var/tmp/ai-defense-manager-shadow
sha256sum \
  app/services/analysis_history.py \
  app/api/analysis.py \
  app/api/wazuh.py

echo "===== PRODUCTION ANALYSIS DB SCHEMA ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

path = "/opt/ai-defense-manager/data/ai-defense.db"
uri = "file:" + path + "?mode=ro"

conn = sqlite3.connect(uri, uri=True)
try:
    columns = conn.execute(
        "PRAGMA table_info(analysis_runs)"
    ).fetchall()
    print("analysis_runs columns:")
    for column in columns:
        print(f"{column[1]} | {column[2]} | notnull={column[3]}")

    count = conn.execute(
        "SELECT COUNT(*) FROM analysis_runs"
    ).fetchone()[0]
    print("analysis_runs row count:", count)

    print("database quick_check:",
          conn.execute("PRAGMA quick_check").fetchone()[0])
finally:
    conn.close()
PY
