# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 6: Minimal ACLs on the Per-Day Directories
# Section: 6.1 The Current ACLs
# Run on: security-core VM 220 (root)
# Script 1 of chapter 6 in this part

echo "=== ALERT DIRECTORY ACL ==="
getfacl -p \
  /var/ossec/logs/alerts \
  /var/ossec/logs/alerts/2026 \
  /var/ossec/logs/alerts/2026/Nov

echo
echo "=== CURRENT JSON FILE ACL ==="
getfacl -p \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json

echo
echo "=== PRODUCTION HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py
