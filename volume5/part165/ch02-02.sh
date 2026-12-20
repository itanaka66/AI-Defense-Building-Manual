# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 2: Checking the Expiry in the Sending Process
# Section: 2.1 Saving and Adding Imports
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && sed -i '/^import subprocess$/a import time' app/services/firewall_authorization_transport.py && sed -i '/    get_pending_authorizations,/a\    mark_authorization_expired,' app/services/firewall_authorization_transport.py
