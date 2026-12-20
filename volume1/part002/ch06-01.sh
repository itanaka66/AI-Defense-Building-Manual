# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.1 Checking the Existing Rules
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 6 in this part

qm guest exec 220 -- bash -c '
echo "===== EXISTING POSTGRESQL RULES ====="
grep -n -A 65 -B 3 "PostgreSQL sanitized JSON event base rule" \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "===== RULE ID COLLISION CHECK ====="
grep -nE "id=\"10010[6-9]\"|id=\"10011[0-9]\"" \
  /var/ossec/etc/rules/local_rules.xml || true

echo
echo "===== EXISTING FREQUENCY RULES ====="
grep -R -nE "frequency=|timeframe=|same_agent|same_source_ip" \
  /var/ossec/etc/rules/local_rules.xml
'
