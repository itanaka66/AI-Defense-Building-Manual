# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 2: Preparing the Filter
# Section: 2.4 Checking the Python Runtime
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 2 in this part

pct exec 109 -- bash -c '
echo "===== PYTHON ====="
python3 --version

echo "===== SYSTEMD ====="
systemctl --version | head -n 1

echo "===== FILTER OUTPUT ====="
ls -l /var/log/postgresql-wazuh/
'
