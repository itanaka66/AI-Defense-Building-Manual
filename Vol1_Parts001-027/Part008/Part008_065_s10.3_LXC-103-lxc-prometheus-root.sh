echo "=== RELOAD PROMETHEUS CONFIGURATION ==="
systemctl reload prometheus

echo
echo "=== SERVICE STATUS ==="
systemctl show prometheus \
  -p ActiveState -p SubState -p MainPID

echo
echo "=== RECENT CONFIGURATION LOGS ==="
journalctl -u prometheus --since "2 minutes ago" --no-pager \
  | tail -30
