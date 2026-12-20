# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 1: Checking the Current Environment
# Section: 1.3 Wazuh State
# Run on: pve
# Script 3 of chapter 1 in this part

echo "===== VM220 NETWORK INTERFACES ====="
qm guest cmd 220 network-get-interfaces

echo
echo "===== VM220 WAZUH SERVICE STATUS ====="
qm guest exec 220 -- bash -lc '
for SVC in wazuh-manager wazuh-indexer wazuh-dashboard; do
    printf "%-20s " "$SVC"
    systemctl is-active "$SVC" 2>/dev/null || true
done
'

echo
echo "===== VM220 WAZUH LISTENING PORTS ====="
qm guest exec 220 -- bash -lc '
ss -lntup 2>/dev/null |
grep -E ":(1514|1515|55000|9200|9300|443|55001)([[:space:]]|$)" || true
'

echo
echo "===== VM220 WAZUH VERSION ====="
qm guest exec 220 -- bash -lc '
if command -v /var/ossec/bin/wazuh-control >/dev/null 2>&1; then
    /var/ossec/bin/wazuh-control info 2>/dev/null | head -30
else
    echo "wazuh-control not found"
fi
'
