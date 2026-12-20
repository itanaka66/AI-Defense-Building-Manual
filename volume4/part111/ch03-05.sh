# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 111 — Chapter 3: Checking on the Shadow DB
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check hashes of the target files in shadow and production, and that the production service is running
# Changes: none (read-only)

sha256sum \
  /opt/ai-defense-manager/app/services/execution_verification.py \
  /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py \
  /opt/ai-defense-manager/app/services/analysis_history.py \
  /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py

printf '\nPRODUCTION_SERVICE='
systemctl is-active ai-defense-manager.service

printf '\nPRODUCTION_DB_CHECK='
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

path = "/opt/ai-defense-manager/data/ai-defense.db"
conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
print(conn.execute("PRAGMA quick_check").fetchone()[0])
conn.close()
PY
