# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 1: Investigating the PostgreSQL Logs
# Section: 1.3 Checking the Log Contents and Existing Wazuh Settings
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 1 in this part

pct exec 109 -- bash -c '
echo "===== POSTGRESQL LOG SAMPLE ====="
tail -n 15 /var/log/postgresql/postgresql-17-main.log

echo "===== WAZUH LOCALFILE CONFIGURATION ====="
grep -n -A 8 -B 2 "<localfile>" /var/ossec/etc/ossec.conf

echo "===== WAZUH POSTGRESQL DECODERS ====="
grep -Ril "postgresql" /var/ossec/ruleset/decoders 2>/dev/null || true
'
