# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 3: Mounting Read-Only
# Section: 3.2 Looking for the Cause
# Run on: pve
# Script 3 of chapter 3 in this part

echo "===== ROUTE TO TRUENAS ====="
ip route get 192.168.0.254

echo "===== NFS TCP PORT ====="
nc -vz -w 3 192.168.0.254 2049

echo "===== MOUNTD TCP PORT ====="
nc -vz -w 3 192.168.0.254 708
