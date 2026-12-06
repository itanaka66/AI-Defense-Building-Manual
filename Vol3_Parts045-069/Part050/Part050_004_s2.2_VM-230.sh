echo "===== VM230: STATIC IPv4 PREPARATION ====="

echo
echo "--- DNS ---"
resolvectl status enp6s18

echo
echo "--- Netplan files ---"
ls -la /etc/netplan 2>/dev/null
grep -RniE 'dhcp4|dhcp6|addresses|routes|gateway|nameservers|renderer' \
  /etc/netplan 2>/dev/null

echo
echo "--- Network management ---"
systemctl is-active systemd-networkd
systemctl is-active NetworkManager

echo
echo "--- Cloud-init ---"
cloud-init status --long 2>/dev/null

echo
echo "--- Current IPv4 and IPv6 ---"
ip -4 address show dev enp6s18
ip -6 address show dev enp6s18

echo
echo "CONFIGURATION_CHANGED=NO"
