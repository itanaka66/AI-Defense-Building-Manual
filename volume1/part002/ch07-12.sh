# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.9 Checks on the Wazuh Side
# Run on: the Proxmox host (root@pve)
# Script 12 of chapter 7 in this part

qm guest exec 220 -- bash -c '
echo "===== SAME SOURCE IP RULE EXAMPLES ====="
grep -R -n -B 4 -A 8 "<same_source_ip" \
  /var/ossec/ruleset/rules \
  /var/ossec/etc/rules 2>/dev/null \
  | head -n 100

echo
echo "===== WAZUH LOGTEST AVAILABLE ====="
ls -l /var/ossec/bin/wazuh-logtest
'
