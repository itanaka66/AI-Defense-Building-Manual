# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 242 — Chapter 2: Placing the Test Public Key on VM 230
# Run on: LXC401
# Script 2 of chapter 2 in this part

base64 -w 0 /etc/firewall-executor-test/inspect-ed25519.pub && printf '\n'
