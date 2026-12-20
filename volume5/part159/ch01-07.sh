# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 1: Preparing for Signing
# Section: 1.3 Adding the Private Key Location to the Settings
# Run on: VM 230
# Script 7 of chapter 1 in this part

sed -i '/wazuh_relay_token_file: str/a\    firewall_authorization_private_key_file: str = "/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem"' /opt/ai-defense-manager/app/core/config.py
