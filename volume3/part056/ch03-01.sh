# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 3: The Network Boundary
# Section: 3.1 Interfaces and Listening Ports
# Run on: VM 230
# Script 1 of chapter 3 in this part

echo "===== VM230: INTERNAL API NETWORK BOUNDARY AUDIT ====="

echo
echo "--- 1. Network interfaces ---"
ip -br address

echo
echo "--- 2. IPv4 routes ---"
ip -4 route show

echo
echo "--- 3. IPv6 routes ---"
ip -6 route show

echo
echo "--- 4. Neighbor table ---"
ip neigh show

echo
echo "--- 5. Firewall service status ---"
for SERVICE in ufw firewalld nftables; do
    printf '%s: ' "$SERVICE"
    systemctl is-active "${SERVICE}.service" 2>/dev/null || true
done

echo
echo "--- 6. UFW status ---"
if command -v ufw >/dev/null 2>&1; then
    ufw status verbose
else
    echo "UFW_NOT_INSTALLED"
fi

echo
echo "--- 7. nftables ruleset (if available) ---"
if command -v nft >/dev/null 2>&1; then
    nft list ruleset
else
    echo "NFT_NOT_INSTALLED"
fi

echo
echo "--- 8. Current listening sockets ---"
ss -lntup

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
