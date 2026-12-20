# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 2: Why NFS Was Not Mounted
# Section: 2.3 Host Load
# Run on: pve
# Script 4 of chapter 2 in this part

echo "===== LOAD AND CPU ====="
uptime
nproc
vmstat 1 5

echo
echo "===== TOP CPU PROCESSES ====="
ps -eo pid,ppid,stat,pcpu,pmem,etime,comm,args --sort=-pcpu | head -25

echo
echo "===== PROCESSES IN UNINTERRUPTIBLE SLEEP ====="
ps -eo pid,ppid,stat,wchan:32,etime,comm,args | awk '$3 ~ /^D/ {print}' | head -40

echo
echo "===== SYSTEMD JOBS ====="
systemctl list-jobs --no-pager

echo
echo "===== DISK IO SUMMARY ====="
iostat -xz 1 3

echo
echo "===== RECENT KERNEL STORAGE ERRORS ====="
journalctl -k -b --since "2026-11-23 06:50:00" --no-pager | grep -Ei 'I/O error|reset|timeout|blocked for more|hung task|buffer I/O|nvme|ata.*error|ext4.*error' | tail -60
