# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 89 — Chapter 2: Why Postfix Cannot Be Reached
# Section: 2.3 How the Network Starts
# Run on: Postfix server
# Script 4 of chapter 2 in this part

echo "===== INTERFACES CONFIGURATION ====="
cat /etc/network/interfaces

echo
echo "===== NETWORKING SERVICE ====="
systemctl status networking --no-pager -l | head -25
systemctl cat networking | head -60

echo
echo "===== NETWORKD SERVICE ====="
systemctl status systemd-networkd --no-pager -l | head -25

echo
echo "===== NETWORKD MANAGED LINKS ====="
networkctl list --no-pager 2>&1 | head -25

echo
echo "===== NETWORK STARTUP LOG ====="
journalctl -b -u networking -u systemd-networkd \
  --no-pager -o short-iso | tail -45
