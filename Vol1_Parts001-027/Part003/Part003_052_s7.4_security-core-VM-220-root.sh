echo "===== READ TEST ====="
runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/alerts.json \
  && echo "PASS: readable" || echo "FAIL: not readable"

echo
echo "===== WRITE TEST ====="
runuser -u wazuh-collector -- test -w /var/ossec/logs/alerts/alerts.json \
  && echo "FAIL: writable" || echo "PASS: not writable"

echo
echo "===== ACTUAL READ TEST ====="
runuser -u wazuh-collector -- head -c 1 /var/ossec/logs/alerts/alerts.json >/dev/null \
  && echo "PASS: file content readable" || echo "FAIL: cannot read file"
