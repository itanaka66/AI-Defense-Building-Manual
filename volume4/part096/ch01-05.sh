# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 1: Investigating What Needs Separating
# Section: 1.2 Processing at Startup and External Connections
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== SETTINGS IMPLEMENTATION ====="
sed -n '1,180p' app/core/config.py

echo
echo "===== NOTIFICATION OUTBOX INITIALIZATION CALLS ====="
grep -RIn 'initialize_notification_outbox' app \
  --include='*.py' 2>/dev/null || true

echo
echo "===== NOTIFICATION WORKER CLI ====="
sed -n '1,130p' app/cli/notification_worker.py

echo
echo "===== NOTIFICATION WORKER EXECUTION ====="
sed -n '1,180p' app/services/notification_worker.py

echo
echo "===== SYSTEMD BACKGROUND SERVICES ====="
systemctl list-units --type=service --all --no-pager \
  | grep -Ei 'ai-defense|notification|dependency|wazuh' || true
