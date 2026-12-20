# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 2: Why NFS Was Not Mounted
# Section: 2.2 The Network at Boot
# Run on: pve
# Script 3 of chapter 2 in this part

echo "===== PVE UPTIME ====="
uptime
who -b

echo
echo "===== NETWORK INTERFACES ====="
ip -br address
ip route

echo
echo "===== NETWORK ONLINE TARGET ====="
systemctl status network-online.target --no-pager
systemctl show network-online.target -p ActiveState -p ActiveEnterTimestamp

echo
echo "===== NETWORK SERVICES ====="
systemctl status networking.service --no-pager
systemctl status systemd-networkd.service --no-pager

echo
echo "===== BOOT NETWORK JOURNAL ====="
journalctl -b --since "2026-11-23 06:49:30" --until "2026-11-23 06:53:30" --no-pager -o short-iso | grep -Ei 'network|vmbr|eno|link|carrier|dhcp|online|nfs|rpc|mount'

echo
echo "===== NFS MOUNT UNIT ====="
systemctl cat mnt-pve-backup.mount

echo
echo "===== RPC STATD STATUS ====="
systemctl status rpc-statd.service --no-pager
