echo "=== COLLECTOR FAILURE WINDOW ==="
journalctl -u wazuh-collector \
  --since "2026-11-18 15:14:50" \
  --until "2026-11-18 15:17:10" \
  --no-pager -o short-iso

echo
echo "=== SYSTEMD FAILURE DETAILS ==="
journalctl \
  --since "2026-11-18 15:14:50" \
  --until "2026-11-18 15:17:10" \
  --no-pager \
  | grep -Ei 'wazuh-collector|failed|failure|traceback|permission|denied|killed|oom|error'
