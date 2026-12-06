echo "===== COLLECTOR JOURNAL ====="
journalctl -u wazuh-collector.service \
  --since "2026-11-18 11:00:48 UTC" \
  --no-pager \
  -o short-iso

echo
echo "===== ERROR COUNTS ====="
journalctl -u wazuh-collector.service \
  --since "2026-11-18 11:00:48 UTC" \
  --no-pager \
  -p warning..emerg \
  | wc -l
