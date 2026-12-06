pct exec 109 -- bash -c '
echo "===== EXISTING POSTGRESQL LOCALFILE REFERENCES ====="
grep -n -i -B 3 -A 5 "postgresql" /var/ossec/etc/ossec.conf || true

echo "===== FILTER OUTPUT DIRECTORY ====="
if [ -e /var/log/postgresql-wazuh ]; then
    stat -c "%U:%G %a %n" /var/log/postgresql-wazuh
else
    echo "Not created"
fi

echo "===== WAZUH LOGCOLLECTOR STATUS ====="
systemctl is-active wazuh-agent
'
