# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.3 Checking for Duplicate Rule IDs
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 5 in this part

qm guest exec 220 -- bash -c '
echo "===== CHECK RULE ID COLLISIONS ====="
grep -RhnE "<rule[[:space:]]+id=\"10010[0-4]\"" \
  /var/ossec/etc/rules /var/ossec/ruleset/rules 2>/dev/null \
  || echo "PASS: IDs 100100-100104 are not in use"
'
