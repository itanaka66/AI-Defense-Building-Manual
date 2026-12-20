# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 4: Adding to DB Initialization
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/firewall_claim_notification.py app/services/notification_worker.py app/services/smtp_notification.py app/services/analysis_history.py && ./venv/bin/python -m unittest tests.test_notification_worker tests.test_firewall_claim_notification -v
