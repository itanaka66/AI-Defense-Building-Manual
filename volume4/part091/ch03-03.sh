# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 3: Checking on a Temporary DB
# Section: 3.2 Retries and the Dead Letter
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== FAILURE / RETRY IMPLEMENTATION ====="
sed -n '105,245p' app/services/notification_outbox.py

echo
echo "===== RETRY TESTS ====="
grep -n -A35 -B8 'retry\|dead_letter\|max_attempts\|lease' \
  tests/test_notification_outbox.py

echo
echo "===== WORKER FAILURE TEST ====="
grep -n -A45 -B8 'test_failure_schedules_retry' \
  tests/test_notification_worker.py
