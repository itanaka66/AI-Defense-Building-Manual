echo "=== COLLECTOR DIRECTORY ACCESS ==="
for path in \
  /var/ossec/logs/alerts \
  /var/ossec/logs/alerts/2026 \
  /var/ossec/logs/alerts/2026/Nov
do
    if sudo -u wazuh-collector test -x "$path"; then
        echo "SEARCH OK: $path"
    else
        echo "SEARCH DENIED: $path"
    fi
done

echo
echo "=== COLLECTOR FILE READ ACCESS ==="
for path in \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json
do
    if sudo -u wazuh-collector test -r "$path"; then
        echo "READ OK: $path"
    else
        echo "READ DENIED: $path"
    fi
done
