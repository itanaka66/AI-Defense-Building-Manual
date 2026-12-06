echo "=== ARCHIVE READ ACCESS ==="
if runuser -u wazuh-collector -- test -r \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz; then
  echo "archive_readable=YES"
else
  echo "archive_readable=NO"
fi

echo
echo "=== ARCHIVE METADATA ==="
stat -c 'owner=%U group=%G mode=%a size=%s inode=%i' \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz
