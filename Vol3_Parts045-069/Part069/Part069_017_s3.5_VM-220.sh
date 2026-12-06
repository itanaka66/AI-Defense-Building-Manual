set -uo pipefail

echo "===== VM220: POST-RELOAD RULE LOADING LOG ====="

echo
echo "--- 1. Analysisd startup and rule loading messages ---"
grep -iE 'analysisd|rules loaded|loaded.*rules|rules.*loaded|loading.*rule' \
  /var/ossec/logs/ossec.log | tail -60

echo
echo "--- 2. Current analysisd process start time ---"
ps -p "$(pgrep -xo wazuh-analysisd)" \
  -o pid=,lstart=,etime=,stat=

echo
echo "--- 3. Production rules file identity ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' \
  /var/ossec/etc/rules/local_rules.xml
sha256sum /var/ossec/etc/rules/local_rules.xml

echo
echo "READ_ONLY_VERIFICATION=YES"
echo "MANAGER_RESTARTED_BY_OPERATOR=NO"
