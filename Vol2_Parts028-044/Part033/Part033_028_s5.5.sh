pct exec 103 -- bash -lc '
systemctl reload prometheus
echo "RELOAD_EXIT=$?"
echo "===== SERVICE STATUS ====="
systemctl is-active prometheus
echo "===== PROMETHEUS PID ====="
systemctl show prometheus -p MainPID
echo "===== RECENT LOG ====="
journalctl -u prometheus -n 15 --no-pager
'
