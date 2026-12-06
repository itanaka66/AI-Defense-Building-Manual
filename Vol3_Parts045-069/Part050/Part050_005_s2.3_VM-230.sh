echo "===== VM230: STATIC IP PRECHANGE AUDIT ====="

echo
echo "--- Complete Netplan configuration ---"
cat /etc/netplan/50-cloud-init.yaml

echo
echo "--- Netplan configuration validation ---"
netplan get

echo
echo "--- IPv4 and IPv6 routes ---"
ip -4 route
ip -6 route

echo
echo "--- Networkd link status ---"
networkctl status enp6s18 --no-pager

echo
echo "--- Current DNS configuration ---"
resolvectl dns enp6s18
resolvectl domain enp6s18

echo
echo "--- Check whether arping is available ---"
command -v arping

echo
echo "--- Check target address 192.168.0.221 ---"
if command -v arping >/dev/null 2>&1; then
  arping -D -I enp6s18 -c 3 -w 5 192.168.0.221
  echo "ARPING_EXIT=$?"
else
  echo "ARPING_NOT_INSTALLED"
fi

echo
echo "NETWORK_CONFIGURATION_CHANGED=NO"
