# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 7: Checking Time Synchronization
# Section: 7.3 The Proxmox Host
# Run on: Proxmox host pve (root)
# Script 3 of chapter 7 in this part

echo "=== PVE TIME ==="
timedatectl status

echo
echo "=== TIME SYNC SERVICES ==="
systemctl is-active chrony.service systemd-timesyncd.service ntp.service 2>/dev/null

echo
echo "=== TIME SYNC PROCESSES ==="
ps -eo pid,comm,args \
  | grep -Ei '[c]hronyd|[n]tpd|[s]ystemd-timesyncd'
