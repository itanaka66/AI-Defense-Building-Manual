# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 3: Preparing the Connection on the Wazuh Manager Side
# Section: 3.4 Installing the PostgreSQL Client
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 3 in this part

qm guest exec 220 -- bash -c '
echo "===== POSTGRESQL CLIENT PACKAGE ====="
apt-cache policy postgresql-client
'
