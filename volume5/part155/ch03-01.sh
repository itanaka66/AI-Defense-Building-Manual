# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 3: Creating the Signing Key
# Section: 3.1 Creating the Private Key on VM 230
# Run on: VM 230
# Script 1 of chapter 3 in this part

test ! -e /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem && echo "SIGNING_KEY_PATH_AVAILABLE" || echo "SIGNING_KEY_PATH_ALREADY_EXISTS"
