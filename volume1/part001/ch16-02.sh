# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 16: Installing on LXC 109 (postgresql)
# Section: 16.1 Checking the Container
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 16 in this part

pct exec 109 -- bash -c '
echo "===== OS ====="
cat /etc/os-release

echo "===== MEMORY ====="
free -h

echo "===== CPU ====="
nproc

echo "===== POSTGRESQL SERVICE ====="
systemctl is-active postgresql

echo "===== POSTGRESQL VERSION ====="
psql --version

echo "===== NETWORK ====="
ip -br addr
'
