echo "===== VM220: RELAY POST-RESTART LISTENER CHECK ====="

echo
echo "--- TCP listener ---"
ss -ltnp '( sport = :8765 )'

echo
echo "--- Process metadata ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState

echo
echo "--- Source hash ---"
sha256sum /opt/ai-defense-relay/relay.py

echo
echo "INDEXER_TEST=NOT_PERFORMED"
echo "VM230_REQUEST=NOT_PERFORMED"
