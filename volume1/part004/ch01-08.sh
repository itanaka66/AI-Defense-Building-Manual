# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.3 Rotation Settings and Compressed Archives
# Run on: security-core VM 220 (root)
# Script 8 of chapter 1 in this part

gzip -t /var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz
echo "gzip exit code: $?"
