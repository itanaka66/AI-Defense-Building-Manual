# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 2: Testing Rule Behavior
# Section: 2.2 Brute Force (100106)
# Run on: VM 220
# Script 2 of chapter 2 in this part

set -uo pipefail

echo "===== VM220: POSTGRESQL BRUTE FORCE CORRELATION TEST ====="

EVENT='{"event":"POSTGRESQL_AUTH_FAILURE","srcip":"192.0.2.10"}'

echo
echo "--- 1. Submit five events in one logtest session ---"
for i in 1 2 3 4 5; do
  printf '%s\n' "$EVENT"
done | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100106"
echo "EXPECTED_LEVEL=12"
echo "EXPECTED_FREQUENCY=5"
echo "EXPECTED_SOURCE_IP=192.0.2.10"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
