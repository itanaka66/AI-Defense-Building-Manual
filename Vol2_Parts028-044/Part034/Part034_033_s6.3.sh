pct exec 103 -- bash -lc '
echo "===== PROMETHEUS RELOAD ====="
systemctl reload prometheus
echo "RELOAD_EXIT=$?"

echo
echo "===== SERVICE STATUS ====="
systemctl is-active prometheus

echo
echo "===== MAIN PID ====="
systemctl show prometheus -p MainPID

echo
echo "===== RECENT LOG ====="
journalctl -u prometheus -n 15 --no-pager
'
