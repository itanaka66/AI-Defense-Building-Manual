# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 50 — Chapter 2: Fixing VM 230's Address
# Section: 2.3 The Whole Configuration, and Address Conflicts
# Run on: VM 230
# Script 4 of chapter 2 in this part

echo "===== VM230: TARGET IPv4 CONFLICT PRECHECK ====="

echo
echo "--- ICMP reachability ---"
ping -c 3 -W 2 192.168.0.221
echo "PING_EXIT=$?"

echo
echo "--- Neighbor cache ---"
ip neigh show 192.168.0.221

echo
echo "--- Current interface and gateway ---"
ip -br address show enp6s18
ip route show default

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
