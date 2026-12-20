# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 174 — Chapter 2: Authorizations That Expired on LXC401
# Section: 2.1 Fixing the Reconciliation Process
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && diff -u app/services/firewall_authorization_transport.py.pre-remote-expiry-state app/services/firewall_authorization_transport.py
