echo "=== WAZUH MONITORING CONFIGURATION ==="
grep -n -A8 -B5 -E 'rotate|compress|alerts|log_alert' \
  /var/ossec/etc/ossec.conf

echo
echo "=== WAZUH MONITORD REFERENCES ==="
grep -RniE 'alerts\.json|ossec-alerts|rotate|compress' \
  /var/ossec/etc \
  /var/ossec/queue \
  2>/dev/null | head -100

echo
echo "=== WAZUH VERSION ==="
/var/ossec/bin/wazuh-control info 2>/dev/null | head -30
