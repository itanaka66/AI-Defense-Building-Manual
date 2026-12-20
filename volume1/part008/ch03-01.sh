# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 3: Installing Node Exporter on the Proxmox Host
# Section: 3.1 Checking the Package
# Run on: Proxmox host pve (root)
# Script 1 of chapter 3 in this part

echo "=== OS VERSION ==="
cat /etc/os-release | grep -E '^(PRETTY_NAME|VERSION_CODENAME)='

echo
echo "=== NODE EXPORTER PACKAGE CANDIDATE ==="
apt-cache policy prometheus-node-exporter
