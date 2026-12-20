# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 8: Creating the Collector
# Section: 8.4 Creating the State Directory and Program Directory
# Run on: security-core VM 220 (root)
# Script 6 of chapter 8 in this part

echo "===== ALERT DIRECTORY FILES ====="
find /var/ossec/logs/alerts \
  -maxdepth 1 -type f \
  -printf '%f | inode=%i | size=%s | modified=%TY-%Tm-%Td %TH:%TM:%TS\n' \
  | sort

echo
echo "===== ALERT FILE STATUS ====="
stat -c 'inode=%i size=%s owner=%U:%G mode=%a modified=%y' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "===== WAZUH ROTATION SETTINGS ====="
grep -E '^(analysisd\.min_rotate_interval|monitord\.rotate_log|monitord\.size_rotate)=' \
  /var/ossec/etc/internal_options.conf

echo
echo "===== ALERT OUTPUT SETTINGS ====="
grep -nE 'jsonout_output|alerts_log|logall_json|log_alert_level' \
  /var/ossec/etc/ossec.conf
