qm guest exec 220 -- bash -c '
echo "===== POSTGRESQL CORRELATION RULE ====="

grep -n -A 14 -B 3 "100106" \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "===== WAZUH LOGTEST ====="

ls -l /var/ossec/bin/wazuh-logtest

echo
echo "===== RULE FILE CHECKSUM ====="

sha256sum /var/ossec/etc/rules/local_rules.xml
'
