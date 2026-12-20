# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 1: What the Isolated Environment Needs
# Section: 1.1 Where Rules Are Loaded From
# Run on: VM 220
# Script 2 of chapter 1 in this part

set -u

echo "===== VM220: ANALYSISD ISOLATION REQUIREMENTS ====="

echo
echo "--- 1. Ruleset configuration block ---"
sed -n '255,290p' /var/ossec/etc/ossec.conf

echo
echo "--- 2. Analysisd executable dependencies ---"
ldd /var/ossec/bin/wazuh-analysisd

echo
echo "--- 3. Analysisd version ---"
/var/ossec/bin/wazuh-analysisd -V 2>&1

echo
echo "--- 4. Wazuh directory sizes ---"
du -sh /var/ossec/bin /var/ossec/etc /var/ossec/ruleset \
  /var/ossec/framework /var/ossec/queue 2>/dev/null || true

echo
echo "--- 5. Required configuration files ---"
find /var/ossec/etc -maxdepth 2 -type f \
  \( -name 'ossec.conf' -o -name 'local_rules.xml' \
     -o -name 'local_decoder.xml' \) \
  -printf '%p (%s bytes)\n'

echo
echo "READ_ONLY_ISOLATION_AUDIT=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
