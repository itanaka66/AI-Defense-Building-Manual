# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.4 Changing the Correlation Rule to Work per Source IP
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 8 in this part

qm guest exec 220 -- bash -c '
echo "===== POSTGRESQL CORRELATION RULE ====="

grep -n -A 14 -B 3 "100106" \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "===== WAZUH LOGTEST ====="

ls -l /var/ossec/bin/wazuh-logtest

echo
echo "===== RULE FILE CHECKSUM ====="

sha256sum /var/ossec/etc/rules/local_rules.xml
'
