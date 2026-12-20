# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 161 — Chapter 1: The Signing Service
# Section: 1.2 Hardening How the Private Key Is Read
# Run on: VM 230
# Script 5 of chapter 1 in this part

stat -c 'type=%F owner=%u:%g mode=%a size=%s' /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem
