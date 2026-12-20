# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 4: Putting It into Production
# Section: 4.3 Keeping History from the Timer
# Run on: VM 230
# Script 4 of chapter 4 in this part

echo "===== MONITOR SERVICE ====="
systemctl cat ai-defense-dependency-monitor.service

echo
echo "===== TIMER CONFIGURATION ====="
systemctl cat ai-defense-dependency-monitor.timer

echo
echo "===== DATABASE DIRECTORY PERMISSIONS ====="
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== SERVICE USER WRITE ACCESS PROBE ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
from pathlib import Path

directory = Path("/opt/ai-defense-manager/data")
database = directory / "ai-defense.db"

print("DB_READABLE:", os.access(database, os.R_OK))
print("DB_WRITABLE:", os.access(database, os.W_OK))
print("DIRECTORY_WRITABLE:", os.access(directory, os.W_OK))
print("DIRECTORY_SEARCHABLE:", os.access(directory, os.X_OK))
PY

echo
echo "===== CURRENT TIMER STATE ====="
systemctl is-active ai-defense-dependency-monitor.timer
