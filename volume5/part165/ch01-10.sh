# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 1: Adding expired to the Outbox
# Section: 1.5 A Function That Marks Expiry
# Run on: VM 230
# Script 10 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -m py_compile app/services/firewall_authorization_outbox.py && grep -n -A75 -B3 'def mark_authorization_expired' app/services/firewall_authorization_outbox.py
