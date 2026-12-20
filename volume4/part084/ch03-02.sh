# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 3: The Relationship Between the Failed Archives and Boots
# Section: 3.1 The journald Records
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== JOURNALD EVENTS: 06:35-07:30 UTC ====="
journalctl -u systemd-journald \
  --since "2026-11-24 06:35:00 UTC" \
  --until "2026-11-24 07:30:00 UTC" \
  --no-pager -o short-iso

echo
echo "===== JOURNALD EVENTS: 20:50-21:15 UTC ====="
journalctl -u systemd-journald \
  --since "2026-11-24 20:50:00 UTC" \
  --until "2026-11-24 21:15:00 UTC" \
  --no-pager -o short-iso

echo
echo "===== EVENT REVIEW COMPLETE ====="
