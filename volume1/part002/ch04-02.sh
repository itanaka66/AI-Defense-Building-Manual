# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 4: Monitoring Settings for the Wazuh Agent
# Section: 4.2 Adding the Monitoring Settings
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 4 in this part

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
