# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.8 Checks Before Applying
# Run on: the Proxmox host (root@pve)
# Script 8 of chapter 6 in this part

qm guest exec 220 -- bash -c '
echo "===== WAZUH MANAGER STATUS ====="
systemctl is-active wazuh-manager

echo
echo "===== CORRELATION RULE ====="
grep -n -A 8 "id=\"100106\"" \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "===== RULE VALIDATION ====="
/var/ossec/bin/wazuh-analysisd -t
'
