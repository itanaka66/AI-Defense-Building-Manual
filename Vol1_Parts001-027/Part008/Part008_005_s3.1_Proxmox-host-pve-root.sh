echo "=== OS VERSION ==="
cat /etc/os-release | grep -E '^(PRETTY_NAME|VERSION_CODENAME)='

echo
echo "=== NODE EXPORTER PACKAGE CANDIDATE ==="
apt-cache policy prometheus-node-exporter
