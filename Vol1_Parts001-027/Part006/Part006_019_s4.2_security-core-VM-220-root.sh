echo "=== ALERT DIRECTORY TREE ==="
find /var/ossec/logs/alerts -maxdepth 5 \
  -printf '%y | inode=%i | size=%s | %p\n' \
  | sort

echo
echo "=== WAZUH ROTATION MESSAGES ==="
grep -iE 'rotat|alerts\.json|alerts\.log' \
  /var/ossec/logs/ossec.log 2>/dev/null \
  | tail -50
