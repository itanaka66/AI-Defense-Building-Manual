# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 3: The Relationship Between the Failed Archives and Boots
# Section: 3.2 Boot History
# Run on: VM 230
# Script 4 of chapter 3 in this part

echo "===== BOOT -3: FINAL EVENTS ====="
journalctl -b -3 -e --no-pager -o short-iso | tail -100

echo
echo "===== BOOT -2: FINAL EVENTS ====="
journalctl -b -2 -e --no-pager -o short-iso | tail -100

echo
echo "===== BOOT END REVIEW COMPLETE ====="
