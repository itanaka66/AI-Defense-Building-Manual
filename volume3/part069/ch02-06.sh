# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 2: Testing Rule Behavior
# Section: 2.6 WARNING (100104)
# Run on: VM 220
# Script 6 of chapter 2 in this part

set -uo pipefail

echo "===== VM220: POSTGRESQL WARNING RULE TEST ====="

echo
echo "--- 1. Confirm WARNING rule definition ---"
grep -n -A7 -B2 '<rule id="100104"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic WARNING event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_WARNING","srcip":"192.0.2.32"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100104"
echo "EXPECTED_LEVEL=4"
echo "EXPECTED_EVENT=POSTGRESQL_WARNING"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
