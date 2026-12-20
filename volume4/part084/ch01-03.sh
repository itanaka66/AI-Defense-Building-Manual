# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 1: Checking the DB Migration and Backups
# Section: 1.3 DB Processing at Startup
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLICATION STARTUP ====="
sed -n '65,115p' app/main.py

echo
echo "===== 2. SQLITE CONNECTION CONFIGURATION ====="
sed -n '1,145p' app/services/analysis_history.py

echo
echo "===== 3. COMPLETE MIGRATION TESTS ====="
sed -n '410,540p' tests/test_execution_gateway.py

echo
echo "===== 4. SYSTEMD SERVICE EXECUTION METADATA ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ExecStart -p WorkingDirectory \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "===== 5. SQLITE CONFIGURATION DROP-IN ====="
sed -n '1,160p' /etc/systemd/system/ai-defense-manager.service.d/20-sqlite.conf

echo
echo "===== 6. DATABASE FILE METADATA ====="
stat -c '%A %U:%G %s bytes %n' \
  /opt/ai-defense-manager/data \
  /opt/ai-defense-manager/data/ai-defense.db \
  2>/dev/null

echo
echo "===== 7. READ-ONLY SQLITE PRAGMA CHECK ====="
python3 - <<'PY'
import sqlite3
from pathlib import Path

p = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = f"file:{p}?mode=ro"
conn = sqlite3.connect(uri, uri=True, timeout=5)
try:
    for pragma in ("journal_mode", "user_version", "foreign_keys"):
        value = conn.execute(f"PRAGMA {pragma}").fetchone()[0]
        print(f"{pragma}={value}")
finally:
    conn.close()
PY

echo
echo "===== 8. INSPECTION COMPLETE ====="
