# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 89 — Chapter 2: Why Postfix Cannot Be Reached
# Section: 2.2 The State of Postfix
# Run on: Postfix server
# Script 2 of chapter 2 in this part

echo "===== CURRENT POSTFIX CHECK ====="
postfix check
echo "POSTFIX_CHECK_EXIT=$?"

echo
echo "===== INTERFACE ADDRESS ====="
ip -4 address show dev eth0

echo
echo "===== NETWORK SERVICES ====="
systemctl is-active networking systemd-networkd NetworkManager 2>/dev/null || true

echo
echo "===== POSTFIX STARTUP JOURNAL ====="
journalctl -u postfix -b --no-pager -o short-iso | tail -25

echo
echo "===== POSTFIX SYSTEMD DEPENDENCIES ====="
systemctl show postfix \
  -p After -p Wants -p Requires -p ExecStartPre
