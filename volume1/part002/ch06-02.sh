# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.2 Backing Up the Rule File
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 6 in this part

qm guest exec 220 -- bash -c '
BACKUP="/var/ossec/etc/rules/local_rules.xml.backup-auth-correlation-$(date +%Y%m%d-%H%M%S)"
cp -a /var/ossec/etc/rules/local_rules.xml "$BACKUP"
echo "===== BACKUP CREATED ====="
ls -l "$BACKUP"
'
