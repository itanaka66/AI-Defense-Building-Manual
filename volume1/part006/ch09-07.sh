# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 9: How Rotation Works and the Restart History
# Section: 9.3 History of the Collector's Stops
# Run on: security-core VM 220 (root)
# Script 7 of chapter 9 in this part

echo "=== COLLECTOR FAILURE WINDOW ==="
journalctl -u wazuh-collector \
  --since "2026-11-18 15:14:50" \
  --until "2026-11-18 15:17:10" \
  --no-pager -o short-iso

echo
echo "=== SYSTEMD FAILURE DETAILS ==="
journalctl \
  --since "2026-11-18 15:14:50" \
  --until "2026-11-18 15:17:10" \
  --no-pager \
  | grep -Ei 'wazuh-collector|failed|failure|traceback|permission|denied|killed|oom|error'
