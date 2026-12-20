# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 1: Preparing for Signing
# Section: 1.3 Adding the Private Key Location to the Settings
# Run on: VM 230
# Script 9 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from app.core.config import settings; p="firewall_authorization_private_key_file"; print(p, "=", getattr(settings, p)); print("field_count =", open("app/core/config.py").read().count(p))'
