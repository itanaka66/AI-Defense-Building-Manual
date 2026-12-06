echo "=== PVE TIME ==="
timedatectl status

echo
echo "=== TIME SYNC SERVICES ==="
systemctl is-active chrony.service systemd-timesyncd.service ntp.service 2>/dev/null

echo
echo "=== TIME SYNC PROCESSES ==="
ps -eo pid,comm,args \
  | grep -Ei '[c]hronyd|[n]tpd|[s]ystemd-timesyncd'
