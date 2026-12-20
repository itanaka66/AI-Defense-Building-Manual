# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 4: Monitoring Settings for the Wazuh Agent
# Section: 4.1 Backing Up the Configuration File
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 4 in this part

pct exec 109 -- bash -c '
BACKUP="/var/ossec/etc/ossec.conf.backup-$(date +%Y%m%d-%H%M%S)"
cp -a /var/ossec/etc/ossec.conf "$BACKUP"
echo "Backup created: $BACKUP"
'
