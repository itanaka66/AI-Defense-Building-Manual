# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.5 Checking the Collector's Log
# Run on: security-core VM 220 (root)
# Script 11 of chapter 12 in this part

echo "===== COLLECTOR JOURNAL ====="
journalctl -u wazuh-collector.service \
  --since "2026-11-18 11:00:48 UTC" \
  --no-pager \
  -o short-iso

echo
echo "===== ERROR COUNTS ====="
journalctl -u wazuh-collector.service \
  --since "2026-11-18 11:00:48 UTC" \
  --no-pager \
  -p warning..emerg \
  | wc -l
