# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 1: Building the Sending Component and the Worker
# Section: 1.3 Integration Tests
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager
set -o pipefail

echo "===== FULL UNIT TEST SUITE ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -v 2>&1 | tail -45

echo
echo "===== SMTP WORKER PUBLIC INTERFACES ====="
grep -nE '^(def |class |[A-Z_]+ =)|smtp_|claim_due|mark_notification|send_notification|except ' \
  app/services/smtp_notification.py \
  app/services/notification_worker.py \
  app/services/notification_outbox.py \
  app/cli/notification_worker.py \
  app/core/config.py | head -100

echo
echo "===== WORKER AND CLI SOURCE REVIEW ====="
sed -n '1,240p' app/services/notification_worker.py
sed -n '1,200p' app/cli/notification_worker.py

echo
echo "===== SMTP SENDER SOURCE REVIEW ====="
sed -n '1,240p' app/services/smtp_notification.py

echo
echo "===== COMPLETE ====="
