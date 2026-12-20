# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.3 Rotation Settings and Compressed Archives
# Run on: security-core VM 220 (root)
# Script 6 of chapter 1 in this part

echo "===== ARCHIVE FILE COUNTS ====="
find /var/ossec/logs/alerts/2026 \
  -type f \
  | awk '
    /\.json$/ { json_count++ }
    /\.json\.gz$/ { json_gz_count++ }
    /\.log$/ { plain_count++ }
    /\.log\.gz$/ { plain_gz_count++ }
    END {
      print "JSON active/archive:", json_count+0
      print "JSON compressed:", json_gz_count+0
      print "LOG active/archive:", plain_count+0
      print "LOG compressed:", plain_gz_count+0
    }'

echo
echo "===== WAZUH MANAGER SERVICE ====="
systemctl status wazuh-manager --no-pager -l

echo
echo "===== MONITORD PROCESS ====="
pgrep -af 'wazuh-monitord|ossec-monitord' || true
