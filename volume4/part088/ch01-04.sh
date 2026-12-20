# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 1: The Current Design
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY HISTORY SCHEMA ====="
grep -n -A 65 '^SCHEMA' app/services/dependency_history.py

echo
echo "===== INCIDENT TRANSITION RECORDING ====="
sed -n '90,190p' app/services/dependency_history.py

echo
echo "===== DEPENDENCY HISTORY TESTS ====="
grep -n '^    def test_' tests/test_dependency_history.py \
  tests/test_dependency_monitor_history_integration.py

echo
echo "===== PRODUCTION NOTIFICATION-RELATED TABLES ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT name, sql
        FROM sqlite_master
        WHERE type='table'
          AND (name LIKE '%dependency%'
               OR name LIKE '%notification%'
               OR name LIKE '%audit%')
        ORDER BY name
    """).fetchall()
    for name, sql in rows:
        print(f"\n--- {name} ---")
        print(sql)
PY
