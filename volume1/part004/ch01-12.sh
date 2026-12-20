# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.5 Backing Up Before the Improvements
# Run on: security-core VM 220 (root)
# Script 12 of chapter 1 in this part

BACKUP="/usr/local/lib/wazuh-collector/collector.py.backup-pre-hardening-20261118"

if [ -e "$BACKUP" ]; then
    echo "ERROR: Backup already exists. No changes made."
    exit 1
fi

cp -a /usr/local/lib/wazuh-collector/collector.py "$BACKUP"

echo "===== BACKUP VERIFICATION ====="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  "$BACKUP"

echo
stat -c '%n Owner=%U Group=%G Mode=%a Size=%s' "$BACKUP"
