# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 2: Deciding How to Watch
# Section: 2.2 Whether the Service User Can Use the DB
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. DATABASE CONNECTION IMPLEMENTATION ====="
sed -n '1,145p' app/services/analysis_history.py

echo
echo "===== 2. EXECUTION SCHEMA ====="
sed -n '1,110p' app/services/execution_gateway.py

echo
echo "===== 3. DATABASE CONNECTION AS SERVICE USER ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.analysis_history import DB_PATH, _connection
from app.services.execution_gateway import expire_stale_executions_from_database

print("IMPORT_OK")
print("DB_PATH:", DB_PATH)
print("DB_EXISTS:", DB_PATH.is_file())
print("DB_PARENT_ACCESS:", DB_PATH.parent.is_dir())
print("TIMEOUT_FUNCTION:", callable(expire_stale_executions_from_database))
PY

echo
echo "===== 4. SYSTEMD VERSION ====="
systemd --version | head -n 1

echo
echo "===== 5. SERVICE USER WRITE ACCESS ====="
runuser -u ai-defense -- test -r /opt/ai-defense-manager/data/ai-defense.db \
  && echo "DB_READ_ACCESS=OK" \
  || echo "DB_READ_ACCESS=FAILED"
runuser -u ai-defense -- test -w /opt/ai-defense-manager/data \
  && echo "DB_DIRECTORY_WRITE_ACCESS=OK" \
  || echo "DB_DIRECTORY_WRITE_ACCESS=FAILED"
