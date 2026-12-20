# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 1: Building the Sending Component and the Worker
# Section: 1.4 Fixing How the Worker Handles Leases
# Run on: VM 230
# Script 10 of chapter 1 in this part

cd /opt/ai-defense-manager
set -o pipefail

echo "===== SMTP / OUTBOX REGRESSION ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v

echo
echo "===== FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -v 2>&1 | tail -35
