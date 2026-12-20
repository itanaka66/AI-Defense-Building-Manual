# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 6: Minimal ACLs on the Per-Day Directories
# Section: 6.2 Adding the ACLs
# Run on: security-core VM 220 (root)
# Script 2 of chapter 6 in this part

setfacl -m u:wazuh-collector:r-x \
  /var/ossec/logs/alerts/2026

setfacl -m u:wazuh-collector:r-x \
  /var/ossec/logs/alerts/2026/Nov

echo "=== UPDATED ACL ==="
getfacl -p \
  /var/ossec/logs/alerts/2026 \
  /var/ossec/logs/alerts/2026/Nov

echo
echo "=== COLLECTOR ACCESS TEST ==="
sudo -u wazuh-collector test -r \
  /var/ossec/logs/alerts/2026 &&
  echo "PASS: year directory readable"

sudo -u wazuh-collector test -x \
  /var/ossec/logs/alerts/2026 &&
  echo "PASS: year directory searchable"

sudo -u wazuh-collector test -r \
  /var/ossec/logs/alerts/2026/Nov &&
  echo "PASS: month directory readable"

sudo -u wazuh-collector test -r \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json &&
  echo "PASS: archived JSON readable"
