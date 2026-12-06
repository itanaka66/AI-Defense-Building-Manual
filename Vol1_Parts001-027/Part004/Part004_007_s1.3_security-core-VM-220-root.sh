echo "===== COMPRESSED JSON ARCHIVE ====="
file /var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz

echo
echo "===== COMPRESSED ARCHIVE METADATA ====="
stat -c 'Owner=%U Group=%G Mode=%a Size=%s Modified=%y' \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz
