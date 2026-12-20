# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.8 Restarting the Manager
# Run on: the Proxmox host (root@pve)
# Script 8 of chapter 5 in this part

qm guest exec 220 -- bash -c '
systemctl restart wazuh-manager

echo "===== MANAGER STATUS ====="
systemctl is-active wazuh-manager

echo
echo "===== RECENT MANAGER LOG ====="
journalctl -u wazuh-manager -n 25 --no-pager
'
