# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 3: Preparing the Connection on the Wazuh Manager Side
# Section: 3.5 Checking the Connection Parameters
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 3 in this part

qm guest exec 220 -- bash -c '
echo "===== PSQL VERSION ====="
psql --version

echo
echo "===== HOSTNAME RESOLUTION ====="
getent hosts postgresql.neomedia.mydns.jp || true

echo
echo "===== DATABASE PORT ====="
nc -vz -w 3 192.168.0.151 5432
'
