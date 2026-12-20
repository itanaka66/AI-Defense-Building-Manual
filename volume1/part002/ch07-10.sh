# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.9 Checks on the Wazuh Side
# Run on: the Proxmox host (root@pve)
# Script 10 of chapter 7 in this part

qm guest exec 220 -- bash -c '
echo "===== POSTGRESQL CORRELATION RULE ====="
grep -n -A 15 -B 3 -E "100101|100106" \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "===== WAZUH VERSION ====="
/var/ossec/bin/wazuh-control info
'
