set -uo pipefail

echo "===== VM220: POSTGRESQL FATAL RULE TEST ====="

echo
echo "--- 1. Confirm FATAL rule definition ---"
grep -n -A7 -B2 '<rule id="100102"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic FATAL event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_FATAL","srcip":"192.0.2.30"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100102"
echo "EXPECTED_LEVEL=10"
echo "EXPECTED_EVENT=POSTGRESQL_FATAL"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
