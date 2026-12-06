echo "===== START FIRST POSTGRESQL LOGICAL BACKUP ====="
systemctl start pg-logical-backup.service
echo "BACKUP_START_EXIT=$?"

echo
echo "===== SERVICE RESULT ====="
systemctl show pg-logical-backup.service \
  -p ActiveState -p SubState -p Result \
  -p ExecMainStartTimestamp -p ExecMainExitTimestamp

echo
echo "===== BACKUP LOG ====="
journalctl -u pg-logical-backup.service -n 100 --no-pager

echo
echo "===== TIMER REMAINS DISABLED ====="
systemctl is-enabled pg-logical-backup.timer 2>&1
systemctl is-active pg-logical-backup.timer 2>&1
