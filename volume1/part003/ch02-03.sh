# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 2: Checking the Network and TLS
# Section: 2.2 Checking the TCP Connection from the Wazuh Manager
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 2 in this part

qm guest exec 220 -- bash -c '
echo "===== POSTGRESQL TCP CONNECTIVITY ====="
nc -vz -w 3 192.168.0.151 5432
'
