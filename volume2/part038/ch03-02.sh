# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 3: Mounting Read-Only
# Section: 3.2 Looking for the Cause
# Run on: pve
# Script 2 of chapter 3 in this part

echo "===== NFS KERNEL MESSAGES ====="
dmesg -T | grep -iE 'nfs|rpc|memory|alloc' | tail -60

echo "===== MEMORY STATUS ====="
free -h

echo "===== NFS CLIENT STATUS ====="
nfsstat -c
