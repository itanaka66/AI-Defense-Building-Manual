# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.2 Investigating the Rotation Method
# Run on: security-core VM 220 (root)
# Script 2 of chapter 1 in this part

echo "===== ALERT LOG FILES ====="
ls -lah /var/ossec/logs/alerts/

echo
echo "===== LOGROTATE CONFIG REFERENCES ====="
grep -RniE 'alerts\.json|/var/ossec/logs' \
  /etc/logrotate.conf \
  /etc/logrotate.d/ \
  2>/dev/null

echo
echo "===== ALERT FILE INODE ====="
stat -c 'File=%n Inode=%i Size=%s Modified=%y' \
  /var/ossec/logs/alerts/alerts.json
