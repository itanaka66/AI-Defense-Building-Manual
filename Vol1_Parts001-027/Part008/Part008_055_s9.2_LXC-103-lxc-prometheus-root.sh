systemctl reload prometheus

echo "=== SERVICE STATUS ==="
systemctl show prometheus -p ActiveState -p SubState -p MainPID

echo
echo "=== RELOAD LOG ==="
journalctl -u prometheus --since "2 minutes ago" --no-pager \
  | tail -20
