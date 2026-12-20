# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 2: Why NFS Was Not Mounted
# Section: 2.4 When the TrueNAS VM Started
# Run on: pve
# Script 6 of chapter 2 in this part

echo "===== PVE GUEST STARTUP SERVICE ====="
systemctl status pve-guests.service --no-pager -l
systemctl cat pve-guests.service

echo
echo "===== PVE GUEST STARTUP SERVICE DEPENDENCIES ====="
systemctl show pve-guests.service \
  -p After -p Before -p Wants -p Requires -p Type -p TimeoutStartUSec

echo
echo "===== VM100 STARTUP OPTIONS ====="
qm config 100 | grep -E '^(onboot|startup|boot|cores|sockets|memory):'

echo
echo "===== VM STARTUP TASK TIMELINE ====="
journalctl -b --no-pager | grep -E 'Starting VM 100|VM 100 started|start VM 100|starting task.*qmstart:100|Started pve-guests'

echo
echo "===== MOUNT UNIT DEPENDENCIES ====="
systemctl show mnt-pve-backup.mount \
  -p After -p Before -p Wants -p Requires -p TimeoutUSec -p JobTimeoutUSec

echo
echo "===== CURRENT NFS RPC READINESS ====="
timeout 5 rpcinfo -t 192.168.0.254 100005 3
timeout 5 rpcinfo -t 192.168.0.254 100003 3
