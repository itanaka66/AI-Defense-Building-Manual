# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 1: Isolating Why There Are 0 Events
# Section: 1.3 The Wazuh Manager Has Stopped
# Run on: VM 220
# Script 5 of chapter 1 in this part

set -euo pipefail

echo "===== 1. WAZUH MANAGER SERVICE STATUS ====="
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== 2. INDEXER SERVICE STATUS ====="
systemctl show wazuh-indexer.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== 3. WAZUH LOG FILE METADATA ====="
for f in \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/alerts.log \
  /var/ossec/logs/ossec.log
do
  if [ -e "$f" ]; then
    stat -c 'FILE=%n SIZE=%s MODIFIED=%y OWNER=%U:%G' "$f"
  else
    echo "MISSING=$f"
  fi
done

echo
echo "===== 4. INDEXER OUTPUT CONFIGURATION LOCATIONS ====="
grep -nE 'indexer|<indexer>|<enabled>|<hosts>|<ssl>|<json>' \
  /var/ossec/etc/ossec.conf \
  | sed -E 's/(password|username|certificate|key)([^<]*<)[^<]*(<\/)/\1\2[REDACTED]\3/Ig' \
  | head -80

echo
echo "===== SERVICE AND LOG METADATA CHECK COMPLETE ====="
