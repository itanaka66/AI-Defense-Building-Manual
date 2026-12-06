set -uo pipefail

echo "===== VM220: POSTGRESQL PANIC RULE TEST ====="

echo
echo "--- 1. Confirm PANIC rule definition ---"
grep -n -A8 -B2 '<rule id="100105"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic PANIC event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_PANIC","srcip":"192.0.2.20"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100105"
echo "EXPECTED_LEVEL=12"
echo "EXPECTED_EVENT=POSTGRESQL_PANIC"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
