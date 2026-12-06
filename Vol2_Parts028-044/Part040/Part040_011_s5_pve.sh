echo "===== ENABLE POSTGRESQL BACKUP TIMER ====="
systemctl enable --now pg-logical-backup.timer
echo "ENABLE_EXIT=$?"

echo
echo "===== ENABLED STATE ====="
systemctl is-enabled pg-logical-backup.timer

echo
echo "===== ACTIVE STATE ====="
systemctl is-active pg-logical-backup.timer

echo
echo "===== TIMER STATUS ====="
systemctl status pg-logical-backup.timer --no-pager -l

echo
echo "===== NEXT SCHEDULE ====="
systemctl list-timers --all pg-logical-backup.timer --no-pager
