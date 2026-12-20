# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 67 — Chapter 2: The Breakage in local_rules.xml
# Section: 2.3 Examining the Structure
# Run on: VM 220
# Script 3 of chapter 2 in this part

echo "===== VM220: LOCAL RULES XML STRUCTURE AND LOAD STATUS ====="

echo
echo "--- 1. Current local_rules.xml with line numbers ---"
nl -ba /var/ossec/etc/rules/local_rules.xml | sed -n '1,45p'

echo
echo "--- 2. Known valid baseline backup ---"
nl -ba /var/ossec/etc/rules/local_rules.xml.backup-20261118-062100

echo
echo "--- 3. Wazuh log references to local rules and XML errors ---"
if [ -f /var/ossec/logs/ossec.log ]; then
    grep -iE 'local_rules|xml|rule.*error|error.*rule|duplicate rule' \
      /var/ossec/logs/ossec.log | tail -60
else
    echo "WAZUH_OSSEC_LOG_NOT_FOUND"
fi

echo
echo "--- 4. Manager service journal errors ---"
journalctl -u wazuh-manager.service -n 80 --no-pager \
  | grep -iE 'error|warning|rule|xml|decoder' \
  | tail -40 || true

echo
echo "--- 5. Manager runtime health ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p NRestarts -p Result

echo
echo "READ_ONLY_INSPECTION=YES"
echo "RULE_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
