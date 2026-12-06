echo "=== STARTUP FILE HANDLING ==="
sed -n '300,390p' /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== INODE SEARCH REFERENCES ==="
grep -n -C 4 'find_inode_file\|open_initial_file' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== ROTATION HANDLING ==="
sed -n '500,680p' /usr/local/lib/wazuh-collector/collector.py
