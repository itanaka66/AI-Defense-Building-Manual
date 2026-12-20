# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 5: Adding Tests
# Run on: VM 230
# Script 4 of chapter 5 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/firewall_claim_notification.py && ./venv/bin/python -m unittest tests.test_smtp_notification tests.test_notification_worker tests.test_firewall_claim_notification -v
