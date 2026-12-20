# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.2 Checking the Proxmox Host Environment
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 11 in this part

echo "===== Proxmox ====="
pveversion -v | head -n 5

echo "===== OS ====="
cat /etc/os-release | grep -E '^(PRETTY_NAME|VERSION_CODENAME)='

echo "===== Architecture ====="
dpkg --print-architecture

echo "===== Network ====="
ping -c 3 192.168.0.220

echo "===== Existing Wazuh Agent ====="
dpkg -l | grep wazuh-agent || true
