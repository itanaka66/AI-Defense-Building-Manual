# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 89 — Chapter 2: Why Postfix Cannot Be Reached
# Section: 2.3 How the Network Starts
# Run on: Postfix server
# Script 3 of chapter 2 in this part

echo "===== WAIT-ONLINE SERVICES ====="
systemctl is-enabled systemd-networkd-wait-online.service 2>/dev/null || true
systemctl is-active systemd-networkd-wait-online.service 2>/dev/null || true
systemctl status systemd-networkd-wait-online.service --no-pager -l 2>/dev/null | head -18

echo
echo "===== NETWORKD WAIT-ONLINE CONFIG ====="
systemctl cat systemd-networkd-wait-online.service 2>/dev/null | head -50

echo
echo "===== NETWORKD CONFIG FILES ====="
find /etc/systemd/network /etc/network -maxdepth 2 -type f \
  \( -name '*.network' -o -name '*.netdev' -o -name 'interfaces' \) \
  -print 2>/dev/null

echo
echo "===== NETWORKD ADDRESS STATE ====="
networkctl status eth0 --no-pager 2>/dev/null | head -30

echo
echo "===== POSTFIX CURRENT STATE ====="
systemctl is-active postfix || true
