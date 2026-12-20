# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 2: Deciding How to Watch
# Section: 2.1 The Current systemd Units and Timers
# Run on: VM 230
# Script 2 of chapter 2 in this part

echo "===== 1. EXISTING FSS TIMER ====="
systemctl cat ai-defense-fss-verify.timer

echo
echo "===== 2. EXISTING FSS SERVICE ====="
systemctl cat ai-defense-fss-verify.service

echo
echo "===== 3. DATABASE CONNECTION ====="
grep -nE 'DB_PATH|def _connection|sqlite3.connect|timeout=' \
  /opt/ai-defense-manager/app/services/analysis_history.py

echo
echo "===== 4. DATABASE AND DIRECTORY PERMISSIONS ====="
namei -l /opt/ai-defense-manager/data
ls -ld /opt/ai-defense-manager /opt/ai-defense-manager/data
ls -l /opt/ai-defense-manager/data

echo
echo "===== 5. APPLICATION CONFIGURATION ====="
sed -n '1,180p' /opt/ai-defense-manager/app/core/config.py

echo
echo "===== 6. PROJECT PYTHON ENTRY POINTS ====="
find /opt/ai-defense-manager/app -maxdepth 3 -type f -name '*.py' -print | sort

echo
echo "===== 7. SERVICE USER ====="
id ai-defense
