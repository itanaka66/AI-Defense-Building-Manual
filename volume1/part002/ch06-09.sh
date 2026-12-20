# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.9 Restarting the Manager
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 6 in this part

qm guest exec 220 -- bash -c '
systemctl restart wazuh-manager

echo "===== MANAGER STATUS ====="
systemctl is-active wazuh-manager

echo
echo "===== MANAGER START TIME ====="
systemctl show wazuh-manager -p ActiveEnterTimestamp
'
