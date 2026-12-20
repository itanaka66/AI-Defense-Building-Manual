# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.2 Investigating the Rotation Method
# Run on: security-core VM 220 (root)
# Script 3 of chapter 1 in this part

echo "===== WAZUH LOGGING CONFIG ====="
grep -nE '^(<global>|</global>|[[:space:]]*<logall>|[[:space:]]*<jsonout_output>|[[:space:]]*<alerts_log>|[[:space:]]*<log_alert_level>)' \
  /var/ossec/etc/ossec.conf

echo
echo "===== ALERT FILE LINK INFORMATION ====="
stat -c '%n device=%d inode=%i links=%h size=%s' \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/alerts.log

echo
echo "===== WAZUH LOG ROTATION REFERENCES ====="
grep -RniE 'alerts\.json|alerts\.log|rotate|compress|log.*size' \
  /var/ossec/etc \
  /var/ossec/bin \
  2>/dev/null | head -80
