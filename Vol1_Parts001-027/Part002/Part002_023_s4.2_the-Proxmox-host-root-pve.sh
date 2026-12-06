pct exec 109 -- bash -c '
cat >> /var/ossec/etc/ossec.conf <<'"'"'EOF'"'"'

<ossec_config>
  <localfile>
    <location>/var/log/postgresql-wazuh/events.log</location>
    <log_format>json</log_format>
  </localfile>
</ossec_config>
EOF

echo "===== ADDED CONFIGURATION ====="
tail -n 12 /var/ossec/etc/ossec.conf
'
