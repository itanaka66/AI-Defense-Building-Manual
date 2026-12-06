echo "=== RUN FUNCTION: INITIALIZATION AND MAIN LOOP ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '450,570p'

echo
echo "=== RUN FUNCTION: ROTATION AND SHUTDOWN ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '570,710p'

echo
echo "=== MODULE ENTRY POINT ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '700,730p'
