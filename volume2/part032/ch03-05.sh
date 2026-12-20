# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 3: Looking for Events That Were Not Saved
# Section: 3.3 The Cause
# Run on: VM 220
# Script 5 of chapter 3 in this part

journalctl -u wazuh-collector.service \
  --since "2026-11-18 00:00:00 UTC" \
  --until "2026-11-18 12:00:00 UTC" \
  --no-pager -o short-iso |
grep -Ei 'starting|established|failed|error|warning|rotation|resume|stopped|exit|restart|permission|alert'
