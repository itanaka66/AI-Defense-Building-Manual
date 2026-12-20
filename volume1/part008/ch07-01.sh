# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 7: Adding Monitoring of security-core
# Section: 7.1 Checking and Installing
# Run on: security-core VM 220 (root)
# Script 1 of chapter 7 in this part

echo "=== OS VERSION ==="
cat /etc/os-release | grep -E '^(PRETTY_NAME|VERSION_CODENAME)='

echo
echo "=== NODE EXPORTER PACKAGE ==="
dpkg-query -W -f='${Status} ${Version}\n' prometheus-node-exporter 2>/dev/null \
  || echo "NOT INSTALLED"

echo
echo "=== PORT 9100 ==="
ss -lntp | grep ':9100' || echo "NOT LISTENING"
