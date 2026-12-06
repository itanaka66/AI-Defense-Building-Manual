echo "=== OS VERSION ==="
cat /etc/os-release | grep -E '^(PRETTY_NAME|VERSION_CODENAME)='

echo
echo "=== NODE EXPORTER PACKAGE ==="
dpkg-query -W -f='${Status} ${Version}\n' prometheus-node-exporter 2>/dev/null \
  || echo "NOT INSTALLED"

echo
echo "=== PORT 9100 ==="
ss -lntp | grep ':9100' || echo "NOT LISTENING"
