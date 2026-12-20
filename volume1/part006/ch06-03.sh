# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 6: Minimal ACLs on the Per-Day Directories
# Section: 6.2 Adding the ACLs
# Run on: security-core VM 220 (root)
# Script 3 of chapter 6 in this part

setfacl -m u:wazuh-collector:r-x \
  /var/ossec/logs/alerts

echo "=== UPDATED ACL ==="
getfacl -p /var/ossec/logs/alerts

echo
echo "=== ACCESS TEST ==="
sudo -u wazuh-collector test -r /var/ossec/logs/alerts &&
  echo "PASS: alerts directory readable"

sudo -u wazuh-collector test -x /var/ossec/logs/alerts &&
  echo "PASS: alerts directory searchable"
