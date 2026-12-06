pct exec 109 -- bash -c '
install -d -o root -g wazuh -m 0750 /var/log/postgresql-wazuh
install -o root -g wazuh -m 0640 /dev/null /var/log/postgresql-wazuh/events.log

echo "===== FILTER DIRECTORY ====="
stat -c "%U:%G %a %n" /var/log/postgresql-wazuh

echo "===== FILTER OUTPUT FILE ====="
stat -c "%U:%G %a %n" /var/log/postgresql-wazuh/events.log

echo "===== WAZUH READ TEST ====="
runuser -u wazuh -- test -r /var/log/postgresql-wazuh/events.log \
  && echo "PASS: Wazuh can read filtered log" \
  || echo "FAIL: Wazuh cannot read filtered log"
'
