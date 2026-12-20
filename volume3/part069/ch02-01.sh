# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 2: Testing Rule Behavior
# Section: 2.1 Authentication Failure (100101)
# Run on: VM 220
# Script 1 of chapter 2 in this part

set -uo pipefail

echo "===== VM220: POSTGRESQL AUTH FAILURE RULE TEST ====="

echo
echo "--- 1. Confirm rule file ---"
grep -n -A12 -B2 '<rule id="100101"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit one synthetic JSON event to wazuh-logtest ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_AUTH_FAILURE","srcip":"192.0.2.10"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "LOGTEST_INPUT_COMPLETE=YES"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
