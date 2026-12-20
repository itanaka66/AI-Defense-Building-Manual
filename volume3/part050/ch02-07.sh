# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 50 — Chapter 2: Fixing VM 230's Address
# Section: 2.6 Checking After Applying
# Run on: VM 230 (console)
# Script 7 of chapter 2 in this part

echo "===== VM230: STATIC IPv4 POST-APPLY VERIFICATION ====="

echo
echo "--- IPv4 address ---"
ip -4 address show dev enp6s18

echo
echo "--- DHCP status in Netplan ---"
netplan get

echo
echo "--- Default route ---"
ip -4 route show default

echo
echo "--- IPv6 status ---"
ip -6 address show dev enp6s18
ip -6 route show default

echo
echo "--- DNS ---"
resolvectl status enp6s18

echo
echo "--- Gateway connectivity ---"
ping -c 3 -W 2 192.168.0.1

echo
echo "--- API listener ---"
ss -lntp '( sport = :8000 )'

echo
echo "--- API health ---"
curl --max-time 5 -sS -i http://127.0.0.1:8000/health

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "NETWORK_CONFIGURATION_CHANGED=YES"
echo "WAZUH_RELAY_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
