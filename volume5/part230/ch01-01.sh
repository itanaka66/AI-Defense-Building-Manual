# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 230 — Chapter 1: Checking the Keys and Files
# Run on: VM 230
# Script 1 of chapter 1 in this part

stat -c '%n | type=%F | owner=%U:%G | mode=%a | size=%s' /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub
