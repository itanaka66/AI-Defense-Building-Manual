# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 230 — Chapter 2: Checking the Service Environment
# Run on: VM 230
# Script 2 of chapter 2 in this part

sudo -u ai-defense test -r /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub && echo "PUBLIC_KEY_READABLE=YES" || echo "PUBLIC_KEY_READABLE=NO"
