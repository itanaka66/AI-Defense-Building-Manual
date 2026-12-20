# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 1: Building the Sending Component and the Worker
# Section: 1.1 Checking the Current Design
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== CLI FILES ====="
find app/cli -maxdepth 1 -type f -printf '%f\n' | sort

echo
echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,240p' app/cli/dependency_monitor.py

echo
echo "===== TIMEOUT MONITOR CLI ====="
sed -n '1,200p' app/cli/execution_timeout_monitor.py

echo
echo "===== TEST STYLE ====="
sed -n '1,180p' tests/test_notification_outbox.py

echo
echo "===== TEST RUNNER / PROJECT METADATA ====="
ls -la | head -35
grep -R -nE 'unittest|pytest|venv/bin/python|dependency-monitor' \
  README* docs app tests /etc/systemd/system 2>/dev/null | head -70

echo
echo "===== CURRENT MONITOR TIMER FILES ====="
systemctl list-timers --all --no-pager | grep -Ei 'dependency|notification' || true
