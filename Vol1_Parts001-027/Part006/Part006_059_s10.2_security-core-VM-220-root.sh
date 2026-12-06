echo "=== LOAD STATE ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '240,330p'

echo
echo "=== FIND INODE AND OPEN INITIAL FILE ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '310,430p'

echo
echo "=== CURRENT PRODUCTION CODE HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py
