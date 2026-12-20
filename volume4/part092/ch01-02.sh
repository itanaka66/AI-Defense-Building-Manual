# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 1: Running the Worker with SMTP Disabled
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== WORKER CLI OPTIONS ====="
sed -n '1,220p' app/cli/notification_worker.py

echo
echo "===== WORKER SERVICE API ====="
sed -n '1,260p' app/services/notification_worker.py

echo
echo "===== OUTBOX TEST FILES ====="
find tests -maxdepth 1 -type f \
  \( -name '*notification*' -o -name '*outbox*' \) \
  -printf '%f\n' | sort

echo
echo "===== WORKER INTEGRATION TEST REFERENCES ====="
grep -R -n -E 'process_notifications|run_worker|send_notification|claim_due_notifications' \
  tests/test_notification* tests/test_outbox* 2>/dev/null | head -60
