echo "===== LIVE RECOVERY ROUTE PROBE ====="

curl --silent --show-error --max-time 5 \
  --request OPTIONS \
  --dump-header - \
  --output /dev/null \
  http://127.0.0.1:8000/api/v1/recovery/00000000-0000-0000-0000-000000000001/resolve

echo
echo "===== SERVICE STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
