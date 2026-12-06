echo "===== AI DEFENSE RELAY: APPROVED SERVICE RESTART ====="

echo
echo "--- Restart service ---"
systemctl restart ai-defense-relay.service
RESTART_STATUS=$?
echo "RESTART_COMMAND_EXIT=$RESTART_STATUS"

echo
echo "--- Active state ---"
systemctl is-active ai-defense-relay.service
ACTIVE_STATUS=$?
echo "ACTIVE_CHECK_EXIT=$ACTIVE_STATUS"

echo
echo "--- Service status ---"
systemctl status ai-defense-relay.service --no-pager -l

echo
echo "--- Main process metadata ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p WorkingDirectory

echo
echo "INDEXER_TEST=NOT_PERFORMED"
echo "VM230_RELAY_REQUEST=NOT_PERFORMED"
echo "DATABASE_ACCESSED=NO"
