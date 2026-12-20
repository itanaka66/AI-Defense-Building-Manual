# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 9: Failures When Saving the State, and a File Descriptor Fix
# Section: 9.7 Checks After Deploying
# Run on: security-core VM 220 (root)
# Script 8 of chapter 9 in this part

echo "=== PRODUCTION DIFF ==="
diff -u \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-step330-28d-20261119 \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== SAVE_STATE ==="
sed -n '249,283p' /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "=== PRODUCTION HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== STATE FILE ==="
stat -c 'owner=%U:%G mode=%a size=%s' \
  /var/lib/wazuh-collector/state.json
