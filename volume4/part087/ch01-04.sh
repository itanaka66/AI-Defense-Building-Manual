# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 1: The History and Detection Module
# Section: 1.1 The Current Design
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY MONITOR SERVICE UNIT ====="
systemctl cat ai-defense-dependency-monitor.service --no-pager

echo
echo "===== DEPENDENCY MONITOR TIMER ====="
systemctl status ai-defense-dependency-monitor.timer --no-pager -l | head -15

echo
echo "===== DEPENDENCY MONITOR CLI REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'get_dependency_status|dependency_monitor' \
  app tests /etc/systemd/system/ai-defense-dependency-monitor.service \
  2>/dev/null | head -35

echo
echo "===== CONFIGURATION DATABASE REFERENCES ====="
grep -n -E 'DB_PATH|DATABASE|dependency|audit' \
  app/core/config.py app/services/analysis_history.py

echo
echo "===== INSPECTION COMPLETE ====="
