set -uo pipefail

echo "===== VM220: POSTGRESQL ERROR RULE TEST ====="

echo
echo "--- 1. Confirm ERROR rule definition ---"
grep -n -A7 -B2 '<rule id="100103"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic ERROR event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_ERROR","srcip":"192.0.2.31"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100103"
echo "EXPECTED_LEVEL=7"
echo "EXPECTED_EVENT=POSTGRESQL_ERROR"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
