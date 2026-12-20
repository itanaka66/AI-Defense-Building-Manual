# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 3: The Relationship Between the Failed Archives and Boots
# Section: 3.2 Boot History
# Run on: VM 230
# Script 3 of chapter 3 in this part

echo "===== BOOT HISTORY ====="
journalctl --list-boots --no-pager

echo
echo "===== WTMP REBOOT / SHUTDOWN HISTORY ====="
if command -v last >/dev/null 2>&1; then
  last -x -F -n 40
else
  echo "last command unavailable"
fi

echo
echo "===== BOOT HISTORY REVIEW COMPLETE ====="
