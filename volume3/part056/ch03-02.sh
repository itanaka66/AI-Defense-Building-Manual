# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 3: The Network Boundary
# Section: 3.2 Firewall and IPv6
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== VM230: KERNEL FIREWALL AND IPV6 SECURITY AUDIT ====="

echo
echo "--- 1. IPv4 iptables rules ---"
if command -v iptables-save >/dev/null 2>&1; then
    iptables-save
else
    echo "IPTABLES_SAVE_NOT_AVAILABLE"
fi

echo
echo "--- 2. IPv6 ip6tables rules ---"
if command -v ip6tables-save >/dev/null 2>&1; then
    ip6tables-save
else
    echo "IP6TABLES_SAVE_NOT_AVAILABLE"
fi

echo
echo "--- 3. Firewall backend ---"
iptables --version 2>/dev/null || true
ip6tables --version 2>/dev/null || true

echo
echo "--- 4. UFW unit details ---"
systemctl show ufw.service \
  -p ActiveState -p SubState -p UnitFileState -p ExecStart \
  --no-pager

echo
echo "--- 5. IPv4/IPv6 forwarding settings ---"
sysctl net.ipv4.ip_forward \
       net.ipv6.conf.all.forwarding \
       net.ipv6.conf.default.forwarding \
       net.ipv6.conf.enp6s18.forwarding

echo
echo "--- 6. IPv6 address scope ---"
ip -6 address show dev enp6s18

echo
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
echo "NETWORK_CONFIGURATION_CHANGED=NO"
