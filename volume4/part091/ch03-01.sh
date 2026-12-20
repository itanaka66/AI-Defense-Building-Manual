# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 3: Checking on a Temporary DB
# Section: 3.1 From Registration to Marking as Sent
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== OUTBOX INTEGRATION TEST ====="
sed -n '1,240p' tests/test_notification_outbox_integration.py

echo
echo "===== OUTBOX API SIGNATURES ====="
grep -n '^def ' app/services/notification_outbox.py

echo
echo "===== WORKER API SIGNATURES ====="
grep -n '^def ' app/services/notification_worker.py

echo
echo "===== WORKER IMPLEMENTATION ====="
sed -n '1,180p' app/services/notification_worker.py

echo
echo "===== DEPENDENCY TRANSITION FORMAT ====="
grep -n -A35 -B8 'enqueue_dependency_transition' app/services/dependency_history.py
