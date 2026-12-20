# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 3: Preparing the Connection on the Wazuh Manager Side
# Section: 3.4 Installing the PostgreSQL Client
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 3 in this part

qm guest exec 220 -- bash -c '
apt-get update &&
DEBIAN_FRONTEND=noninteractive apt-get install -y postgresql-client
'
