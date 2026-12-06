echo "=== MAIN LOOP AND EXCEPTION HANDLING ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '450,510p;650,710p'

echo
echo "=== EXCEPTION HANDLERS ==="
grep -n -E 'except |finally:|raise |sys\.exit|SystemExit|KeyboardInterrupt' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== SYSTEMD START LIMIT HISTORY ==="
journalctl -u wazuh-collector \
  --since "2026-11-18 15:14:50" \
  --until "2026-11-18 15:17:10" \
  --no-pager \
  | grep -Ei 'start request repeated|start-limit|scheduled restart|failed'
