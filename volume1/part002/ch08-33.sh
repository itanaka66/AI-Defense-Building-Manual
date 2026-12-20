# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.9 Applying the Rules to the Manager
# Run on: the Proxmox host (root@pve)
# Script 33 of chapter 8 in this part

qm guest exec 220 -- bash -c '
set -e

echo "===== RESTART WAZUH MANAGER ====="
systemctl restart wazuh-manager

echo
echo "===== SERVICE STATUS ====="
systemctl is-active wazuh-manager

echo
echo "===== ANALYSISD PROCESS ====="
pgrep -a wazuh-analysisd
'
