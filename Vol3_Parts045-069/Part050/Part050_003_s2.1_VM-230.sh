echo "===== VM230: NETWORK CONFIGURATION AUDIT ====="

echo
echo "--- Interface addresses ---"
ip -br address

echo
echo "--- Interface MAC ---"
ip link show enp6s18

echo
echo "--- Routing ---"
ip route

echo
echo "--- DHCP client configuration ---"
grep -RniE 'dhcp|192\.168\.0\.33|192\.168\.0\.221' \
  /etc/network/interfaces \
  /etc/network/interfaces.d \
  /etc/systemd/network \
  /etc/NetworkManager/system-connections \
  2>/dev/null

echo
echo "--- Current listener addresses ---"
ss -lntp

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
