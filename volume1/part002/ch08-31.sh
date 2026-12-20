# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.9 Applying the Rules to the Manager
# Run on: the Proxmox host (root@pve)
# Script 31 of chapter 8 in this part

qm guest exec 220 -- bash -c '
echo "===== RULE BACKUPS ====="
ls -lht /var/ossec/etc/rules/local_rules.xml.backup* 2>/dev/null | head -n 10

echo
echo "===== CURRENT RULE FILE ====="
stat -c "%U:%G %a %s bytes %y %n" \
  /var/ossec/etc/rules/local_rules.xml
'
