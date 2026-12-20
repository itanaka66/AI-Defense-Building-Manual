# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 1: Checking the Current Application
# Section: 1.5 Users and Permissions
# Run on: ai-defense-manager VM 230 (root)
# Script 18 of chapter 1 in this part

stat -c '%A %U:%G %s bytes %n' /etc/ai-defense-manager/credentials/relay-ca.crt /etc/ai-defense-manager/credentials/relay-api.token && runuser -u ai-defense -- test -r /etc/ai-defense-manager/credentials/relay-ca.crt && runuser -u ai-defense -- test -r /etc/ai-defense-manager/credentials/relay-api.token && echo CREDENTIAL_ACCESS_OK
