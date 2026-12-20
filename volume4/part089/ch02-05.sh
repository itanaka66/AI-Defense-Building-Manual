# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 89 — Chapter 2: Why Postfix Cannot Be Reached
# Section: 2.3 How the Network Starts
# Run on: Postfix server
# Script 5 of chapter 2 in this part

echo "===== IFUPDOWN2 VERSION ====="
ifquery --version 2>&1 | head -5
dpkg-query -W ifupdown2 2>/dev/null

echo
echo "===== IPV6 CONFIGURATION SUPPORT ====="
ifquery --list 2>&1
ifquery eth0 2>&1 | head -35

echo
echo "===== IPV6 ADDRESS AND ROUTE ====="
ip -6 address show dev eth0
ip -6 route show

echo
echo "===== IPV6 SYSCTL ====="
sysctl net.ipv6.conf.eth0.disable_ipv6 \
       net.ipv6.conf.all.disable_ipv6 2>/dev/null

echo
echo "===== NETWORK CONFIGURATION REFERENCES ====="
grep -R -nE 'inet6|accept_ra|dhcp6|slaac|IPv6' \
  /etc/network /etc/ifupdown2 2>/dev/null | head -45
