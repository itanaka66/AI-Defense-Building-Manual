# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 1: Checking the Current Design
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,180p' app/cli/dependency_monitor.py

echo
echo "===== DEPENDENCY HISTORY TRANSACTION ====="
sed -n '55,190p' app/services/dependency_history.py

echo
echo "===== NOTIFICATION WORKER ====="
sed -n '1,150p' app/services/notification_worker.py

echo
echo "===== WORKER CLI ====="
sed -n '1,140p' app/cli/notification_worker.py

echo
echo "===== DATABASE PATH CONFIG ====="
grep -nE 'db_path|DATABASE|SQLITE|data/' app/core/config.py | head -35

echo
echo "===== ACTIVE DEPENDENCY MONITOR TIMER ====="
systemctl list-timers --all --no-pager | grep -i dependency || true
