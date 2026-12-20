# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.5 Backing Up Before the Improvements
# Run on: security-core VM 220 (root)
# Script 11 of chapter 1 in this part

echo "===== COLLECTOR BACKUP ====="
stat -c 'Owner=%U Group=%G Mode=%a Size=%s Modified=%y' \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-duplicate-handling-20261118

echo
echo "===== BACKUP SHA256 ====="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-duplicate-handling-20261118

echo
echo "===== CURRENT SOURCE SHA256 ====="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py
