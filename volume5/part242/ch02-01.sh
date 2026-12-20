# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 242 — Chapter 2: Placing the Test Public Key on VM 230
# Run on: VM 230
# Script 1 of chapter 2 in this part

test ! -e /etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub && echo TEST_PUBLIC_KEY_DESTINATION_AVAILABLE || echo TEST_PUBLIC_KEY_DESTINATION_EXISTS
