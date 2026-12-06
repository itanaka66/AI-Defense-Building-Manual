echo "=== COLLECTOR RUN / DB CONNECTION FLOW ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '450,545p;640,700p'
