# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 195 — Chapter 4: Tests
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest discover -s tests -p 'test_firewall_claim_outbox.py' -v
