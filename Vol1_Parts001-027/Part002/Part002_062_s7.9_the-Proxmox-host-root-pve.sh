qm guest exec 220 -- bash -c '
echo "===== POSTGRESQL CORRELATION RULE ====="
grep -n -A 15 -B 3 -E "100101|100106" \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "===== WAZUH VERSION ====="
/var/ossec/bin/wazuh-control info
'
