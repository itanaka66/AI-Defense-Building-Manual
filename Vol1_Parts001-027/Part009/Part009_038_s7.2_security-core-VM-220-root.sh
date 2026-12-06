echo "=== TIME SYNC SERVICES ==="
systemctl is-active chrony.service systemd-timesyncd.service ntp.service 2>/dev/null

echo
echo "=== TIME SYNC STATUS ==="
systemctl list-units --type=service --all --no-legend \
  | grep -Ei 'chrony|timesyncd|ntp' \
  | sed -E 's/[[:space:]]+/ /g'
