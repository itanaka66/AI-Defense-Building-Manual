# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 2: Preparing the Filter
# Section: 2.1 Checking the Existing Settings and Output Location
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 2 in this part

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
