# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.3 Rotation Settings and Compressed Archives
# Run on: security-core VM 220 (root)
# Script 7 of chapter 1 in this part

echo "===== COMPRESSED JSON ARCHIVE ====="
file /var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz

echo
echo "===== COMPRESSED ARCHIVE METADATA ====="
stat -c 'Owner=%U Group=%G Mode=%a Size=%s Modified=%y' \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz
