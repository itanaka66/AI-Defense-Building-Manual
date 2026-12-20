# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 2: Why NFS Was Not Mounted
# Section: 2.4 When the TrueNAS VM Started
# Run on: pve
# Script 5 of chapter 2 in this part

echo "===== VM100 STATUS AND CONFIG ====="
qm status 100
qm config 100 | grep -E '^(onboot|startup|boot|cores|sockets|memory):'

echo
echo "===== VM100 PROCESS START TIME ====="
ps -p 8278 -o pid,lstart,etime,stat,pcpu,comm

echo
echo "===== VM100 QEMU START JOURNAL ====="
journalctl -b --no-pager | grep -E '100 \(TrueNAS\)|vm-100|VM 100|qmstart|QEMU.*100' | head -60

echo
echo "===== NETWORK ONLINE SERVICES ====="
systemctl status networking.service network-online.target --no-pager -l
systemctl status ifupdown-wait-online.service --no-pager -l

echo
echo "===== NETWORK ONLINE UNIT CONFIGURATION ====="
systemctl cat networking.service
systemctl cat ifupdown-wait-online.service

echo
echo "===== NFS MOUNT UNIT CONFIGURATION ====="
systemctl cat mnt-pve-backup.mount
