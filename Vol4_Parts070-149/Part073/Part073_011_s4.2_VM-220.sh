set -euo pipefail

echo "===== 1. RESTART WAZUH RELAY ====="
systemctl restart ai-defense-relay.service

echo
echo "===== 2. SERVICE STATUS ====="
systemctl is-active ai-defense-relay.service
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID \
  -p NRestarts -p ExecMainStartTimestamp --no-pager

echo
echo "===== 3. LISTENING SOCKET ====="
ss -ltnp 'sport = :8765'

echo
echo "===== 4. STARTUP JOURNAL ====="
journalctl -u ai-defense-relay.service -n 8 --no-pager \
  -o short-iso

echo
echo "===== 5. RELAY SOURCE HASH ====="
sha256sum /opt/ai-defense-relay/relay.py

echo
echo "===== RELAY RESTART VERIFICATION COMPLETE ====="
