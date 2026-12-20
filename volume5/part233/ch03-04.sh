# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 3: Integrating into the Worker
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_notification_worker tests.test_firewall_claim_notification -v
