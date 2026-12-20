# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 9: Checking and Fixing the DB Insert
# Section: 9.4 Backing Up Before the Fix
# Run on: security-core VM 220 (root)
# Script 6 of chapter 9 in this part

BACKUP=/usr/local/lib/wazuh-collector/collector.py.backup-before-duplicate-handling-20261118

if [ -e "$BACKUP" ]; then
    echo "ERROR: backup already exists; stopping"
    exit 1
fi

cp -a /usr/local/lib/wazuh-collector/collector.py "$BACKUP"

echo "===== BACKUP ====="
ls -l "$BACKUP"

echo
echo "===== SHA256 ====="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  "$BACKUP"
