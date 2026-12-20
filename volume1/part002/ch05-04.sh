# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.4 Backing Up the Rule File
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 5 in this part

qm guest exec 220 -- bash -c '
BACKUP="/var/ossec/etc/rules/local_rules.xml.backup-$(date +%Y%m%d-%H%M%S)"
cp -a /var/ossec/etc/rules/local_rules.xml "$BACKUP"
echo "Backup created: $BACKUP"
ls -l "$BACKUP"
'
