# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 49 — Chapter 1: Examining the Relay
# Section: 1.1 The Service on Port 8765
# Run on: VM 220
# Script 1 of chapter 1 in this part

echo "===== VM220: RELAY ENDPOINT SERVICE AUDIT ====="

echo
echo "--- TCP listener on port 8765 ---"
ss -ltnp '( sport = :8765 )'

echo
echo "--- Candidate service units ---"
systemctl list-units --type=service --all --no-legend |
  grep -Ei 'relay|wazuh|filter' |
  sed -E 's/[[:space:]]+/ /g'

echo
echo "--- Candidate installed unit files ---"
systemctl list-unit-files --type=service --no-legend |
  grep -Ei 'relay|wazuh|filter'

echo
echo "NO_SERVICE_RESTART=YES"
echo "NO_NETWORK_REQUESTS=YES"
echo "NO_CONFIGURATION_CHANGES=YES"
