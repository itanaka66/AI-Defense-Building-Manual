# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.2 Checking the Existing Rules
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 5 in this part

qm guest exec 220 -- bash -c '
echo "===== WAZUH MANAGER STATUS ====="
systemctl is-active wazuh-manager

echo
echo "===== LOCAL RULE FILE ====="
ls -lh /var/ossec/etc/rules/local_rules.xml

echo
echo "===== EXISTING LOCAL RULES ====="
sed -n "1,220p" /var/ossec/etc/rules/local_rules.xml
'
