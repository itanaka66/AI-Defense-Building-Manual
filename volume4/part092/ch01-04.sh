# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 1: Running the Worker with SMTP Disabled
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration \
  -v
