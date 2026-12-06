pct exec 103 -- bash -lc '
echo "===== RELOAD CAPABILITY ====="
systemctl show prometheus -p CanReload -p ExecReload -p ActiveState -p MainPID
echo "===== SERVICE UNIT ====="
systemctl cat prometheus
'
