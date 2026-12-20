# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 1: Checking the Current Design
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== DEPENDENCY CLI TESTS ====="
grep -RInE 'run_monitor_with_history|dependency_monitor|enqueue_notifications' tests \
  --include='test_*.py' | head -60

echo
echo "===== OUTBOX INTEGRATION TESTS ====="
sed -n '1,260p' tests/test_notification_outbox_integration.py

echo
echo "===== DEPENDENCY MONITOR CLI TEST FILES ====="
find tests -maxdepth 2 -type f -iname '*dependency*' -o -iname '*notification*' \
  | sort | head -50

echo
echo "===== HISTORY SCHEMA INITIALIZATION ====="
sed -n '1,65p' app/services/dependency_history.py
