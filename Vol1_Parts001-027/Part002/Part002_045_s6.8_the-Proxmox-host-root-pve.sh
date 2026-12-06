qm guest exec 220 -- bash -c '
echo "===== WAZUH MANAGER STATUS ====="
systemctl is-active wazuh-manager

echo
echo "===== CORRELATION RULE ====="
grep -n -A 8 "id=\"100106\"" \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "===== RULE VALIDATION ====="
/var/ossec/bin/wazuh-analysisd -t
'
