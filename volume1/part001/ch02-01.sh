# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 2: Surveying the Proxmox Environment
# Section: 2.1 Collecting Environment Information
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 2 in this part

echo "===== PROXMOX VERSION ====="
pveversion -v

echo "===== MEMORY ====="
free -h

echo "===== CPU ====="
lscpu | grep -E 'CPU\(s\)|Model name'

echo "===== VIRTUAL MACHINES ====="
qm list

echo "===== LXC CONTAINERS ====="
pct list

echo "===== NETWORK INTERFACES ====="
ip -br addr

echo "===== ROUTING ====="
ip route

echo "===== NETWORK CONFIGURATION ====="
cat /etc/network/interfaces

echo "===== STORAGE ====="
pvesm status

echo "===== PROXMOX FIREWALL ====="
pve-firewall status

echo "===== KUBERNETES NODES ====="
kubectl get nodes -o wide 2>/dev/null || true
